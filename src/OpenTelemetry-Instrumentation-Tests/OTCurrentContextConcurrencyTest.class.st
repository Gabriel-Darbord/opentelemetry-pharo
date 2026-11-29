"
I check that the current context stays per process when many processes at different priorities attach and detach contexts at once, while short-lived processes die with contexts still attached and higher-priority processes preempt the others.

Each process must always read back the context it attached, long-lived processes must keep their context throughout, and once the dead processes are collected the table of contexts must hold no entry for them and stay consistent.
"
Class {
	#name : 'OTCurrentContextConcurrencyTest',
	#superclass : 'TestCase',
	#instVars : [
		'contextKey',
		'failures',
		'errors',
		'lostContexts',
		'failureLock',
		'stopping',
		'failureKinds'
	],
	#category : 'OpenTelemetry-Instrumentation-Tests',
	#package : 'OpenTelemetry-Instrumentation-Tests'
}

{ #category : 'private' }
OTCurrentContextConcurrencyTest >> attachAndDetachRound: anObject [

	| inner innerToken outer outerToken |
	outer := self contextFor: anObject.
	inner := self contextFor: anObject -> #inner.
	outerToken := OpenTelemetry attachContext: outer.
	self check: OpenTelemetry currentContext == outer as: 'outer context not read back after attach'.
	innerToken := OpenTelemetry attachContext: inner.
	self check: OpenTelemetry currentContext == inner as: 'inner context not read back after attach'.
	self check: (OpenTelemetry detachContext: innerToken) as: 'inner detach refused'.
	self check: OpenTelemetry currentContext == outer as: 'outer context not restored by detach'.
	self check: (OpenTelemetry detachContext: outerToken) as: 'outer detach refused'.
	self check: OpenTelemetry currentContext isEmpty as: 'context not empty after last detach'
]

{ #category : 'private' }
OTCurrentContextConcurrencyTest >> check: aBoolean as: aString [

	aBoolean ifFalse: [
			failureLock critical: [
					failures := failures + 1.
					failureKinds add: aString , ' at priority ' , Processor activeProcess priority printString ] ]
]

{ #category : 'private' }
OTCurrentContextConcurrencyTest >> contextFor: anObject [

	^ OTContext new withValueAt: contextKey put: anObject
]

{ #category : 'private' }
OTCurrentContextConcurrencyTest >> contextTableReport [
	"Answer what the table of current contexts holds once the run is over. Where weak keys are not ephemerons, the entry of a collected key stays in the table until the table drops it, so flush those first. An entry is stale if its process has terminated, or if its process was collected and the entry still holds a context."

	| table |
	table := OTSpan currentContextsByProcess.
	^ table critical: [
			  | duplicates entries keys stale unreachable |
			  (table respondsTo: #finalizeValues) ifTrue: [ table finalizeValues ].
			  entries := table array select: [ :each | each notNil and: [ each key notNil or: [ each value notNil ] ] ].
			  keys := IdentitySet new.
			  duplicates := stale := unreachable := 0.
			  entries do: [ :each |
					  (each key isNil or: [ each key isTerminated ]) ifTrue: [ stale := stale + 1 ].
					  each key ifNotNil: [ :process |
							  (keys includes: process)
								  ifTrue: [ duplicates := duplicates + 1 ]
								  ifFalse: [ keys add: process ].
							  (table at: process ifAbsent: [ nil ]) == each value ifFalse: [ unreachable := unreachable + 1 ] ] ].
			  Dictionary new
				  at: #tally put: table size;
				  at: #entries put: entries size;
				  at: #stale put: stale;
				  at: #duplicates put: duplicates;
				  at: #unreachable put: unreachable;
				  yourself ]
]

{ #category : 'running' }
OTCurrentContextConcurrencyTest >> defaultTimeLimit [

	^ 120 seconds
]

{ #category : 'private' }
OTCurrentContextConcurrencyTest >> forkChurnerSignalling: aSemaphore [
	"Fork short-lived processes that die with a context still attached, so that collecting them removes entries from the table while the workers use it."

	[
		| count |
		count := 0.
		[
			[ stopping ] whileFalse: [
					25 timesRepeat: [
							count := count + 1.
							[ OpenTelemetry currentContext: (self contextFor: count) ] forkAt: 37 named: 'ot-stress-churn' ].
					count \\ 500 = 0 ifTrue: [ Smalltalk garbageCollectMost ].
					(Delay forMilliseconds: 1) wait ] ]
			on: Error
			do: [ :error | self noteError: error ].
		aSemaphore signal ] forkAt: 44 named: 'ot-stress-churner'
]

{ #category : 'private' }
OTCurrentContextConcurrencyTest >> forkPreemptorAt: aPriority every: milliseconds [
	"Wake up often at a priority above everyone else and use the table, preempting whoever is in the middle of using it."

	[
		[
			[ stopping ] whileFalse: [
					| context token |
					(Delay forMilliseconds: milliseconds) wait.
					context := self contextFor: aPriority.
					token := OpenTelemetry attachContext: context.
					self check: OpenTelemetry currentContext == context as: 'preemptor context not read back'.
					self check: (OpenTelemetry detachContext: token) as: 'preemptor detach refused' ] ]
			on: Error
			do: [ :error | self noteError: error ] ] forkAt: aPriority named: 'ot-stress-preemptor'
]

{ #category : 'private' }
OTCurrentContextConcurrencyTest >> forkSleeper: anIndex waitingOn: goSemaphore signalling: doneSemaphore [
	"Keep a context attached for the whole run, then check it is still there."

	[
		| context |
		context := self contextFor: #sleeper -> anIndex.
		OpenTelemetry currentContext: context.
		goSemaphore wait.
		OpenTelemetry currentContext == context ifFalse: [ failureLock critical: [ lostContexts := lostContexts + 1 ] ].
		OpenTelemetry currentContext: nil.
		doneSemaphore signal ] forkAt: 39 named: 'ot-stress-sleeper'
]

{ #category : 'private' }
OTCurrentContextConcurrencyTest >> forkWorker: anIndex iterations: anInteger priority: aPriority signalling: aSemaphore [
	"Attach and detach in a loop. Yielding lets workers of the same priority interleave, and waiting on a delay lets lower priorities run until this worker wakes up and preempts them."

	[
		[
			1 to: anInteger do: [ :round |
					self attachAndDetachRound: anIndex -> round.
					round \\ 50 = 0
						ifTrue: [ (Delay forMilliseconds: 1) wait ]
						ifFalse: [ round \\ 5 = 0 ifTrue: [ Processor yield ] ] ] ]
			on: Error
			do: [ :error | self noteError: error ].
		aSemaphore signal ] forkAt: aPriority named: 'ot-stress-worker'
]

{ #category : 'private' }
OTCurrentContextConcurrencyTest >> noteError: anError [

	failureLock critical: [ errors add: anError class name , ': ' , anError messageText asString ]
]

{ #category : 'running' }
OTCurrentContextConcurrencyTest >> setUp [

	super setUp.
	OpenTelemetry resetCurrentContext.
	contextKey := OTContext createKeyNamed: 'otel.stress'.
	failures := 0.
	errors := OrderedCollection new.
	failureKinds := Bag new.
	lostContexts := 0.
	failureLock := Semaphore forMutualExclusion.
	stopping := false
]

{ #category : 'private' }
OTCurrentContextConcurrencyTest >> stressWithWorkers: workerCount iterations: anInteger sleepers: sleeperCount [
	"Run the workers, sleepers, churner and preemptors together and answer what went wrong."

	| churnerDone done go priorities report sleepersDone timedOut |
	done := Semaphore new.
	go := Semaphore new.
	sleepersDone := Semaphore new.
	churnerDone := Semaphore new.
	timedOut := 0.
	priorities := #( 30 35 40 45 ).
	1 to: sleeperCount do: [ :index | self forkSleeper: index waitingOn: go signalling: sleepersDone ].
	self forkChurnerSignalling: churnerDone.
	#( 46 47 48 ) doWithIndex: [ :priority :milliseconds | self forkPreemptorAt: priority every: milliseconds ].
	1 to: workerCount do: [ :index |
			self
				forkWorker: index
				iterations: anInteger
				priority: (priorities at: index \\ priorities size + 1)
				signalling: done ].
	workerCount timesRepeat: [ (done waitTimeoutMilliseconds: 60000) ifTrue: [ timedOut := timedOut + 1 ] ].
	stopping := true.
	churnerDone waitTimeoutMilliseconds: 5000.
	sleeperCount timesRepeat: [ go signal ].
	sleeperCount timesRepeat: [ (sleepersDone waitTimeoutMilliseconds: 5000) ifTrue: [ timedOut := timedOut + 1 ] ].
	(Delay forMilliseconds: 20) wait.
	3 timesRepeat: [
			Smalltalk garbageCollect.
			(Delay forMilliseconds: 50) wait ].
	report := self contextTableReport.
	report
		at: #failures put: failures;
		at: #failureKinds put: failureKinds sortedCounts asArray;
		at: #lostContexts put: lostContexts;
		at: #errors put: errors asArray;
		at: #timedOut put: timedOut.
	^ report
]

{ #category : 'running' }
OTCurrentContextConcurrencyTest >> tearDown [

	stopping := true.
	(Process allInstances select: [ :each | (each name beginsWith: 'ot-stress') and: [ each isTerminated not ] ]) do: [ :each |
		each terminate ].
	OpenTelemetry resetCurrentContext.
	super tearDown
]

{ #category : 'tests' }
OTCurrentContextConcurrencyTest >> testContextTableOperationsWaitWhileAnotherProcessUsesIt [
	"A process of higher priority that preempts the one using the table must wait for it, whether it reads, writes or removes an entry. The Finalization Process removes the entry of a collected process with #removeKey:ifAbsent:."

	| context finished table |
	context := self contextFor: #waiting.
	table := OTSpan currentContextsByProcess.
	finished := OrderedCollection new.
	table critical: [
			[
				OpenTelemetry currentContext: context.
				finished add: #write ] forkAt: Processor activePriority + 1 named: 'ot-stress-write'.
			[
				OpenTelemetry currentContext.
				finished add: #read ] forkAt: Processor activePriority + 1 named: 'ot-stress-read'.
			[
				table removeKey: Processor activeProcess ifAbsent: [ ].
				finished add: #remove ] forkAt: Processor activePriority + 1 named: 'ot-stress-remove'.
			self assert: finished isEmpty ].
	self assert: finished asSet equals: #( #write #read #remove ) asSet
]

{ #category : 'tests' }
OTCurrentContextConcurrencyTest >> testCurrentContextStaysPerProcessUnderConcurrentUse [

	| report |
	report := self stressWithWorkers: 24 iterations: 8000 sleepers: 200.
	self assert: (report at: #errors) isEmpty description: [ (report at: #errors) printString ].
	self assert: (report at: #timedOut) equals: 0.
	self assert: (report at: #failures) = 0 description: [ (report at: #failureKinds) printString ].
	self assert: (report at: #lostContexts) equals: 0.
	self assert: (report at: #duplicates) equals: 0.
	self assert: (report at: #unreachable) equals: 0.
	self assert: (report at: #stale) equals: 0.
	self assert: (report at: #tally) equals: (report at: #entries)
]
