"
I check that the current context stays per process when many processes at different priorities attach and detach contexts at once, while short-lived processes die with contexts still attached and higher-priority processes preempt the others.

Each process must always read back the context it attached, long-lived processes must keep their context throughout, and once the dead processes are collected the table of contexts must hold no entry for them and stay consistent. The image's finalization, which removes those entries, must never wait for a process that holds the table.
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
OTCurrentContextConcurrencyTest >> collectGarbageUntil: aBlock [
	"Collect garbage and let the image's finalization run, until aBlock answers true or three seconds have passed. Answer what aBlock answers last."

	| deadline |
	deadline := Time millisecondClockValue + 3000.
	[ aBlock value ] whileFalse: [
			Time millisecondClockValue > deadline ifTrue: [ ^ false ].
			Smalltalk garbageCollect.
			(Delay forMilliseconds: 10) wait ].
	^ true
]

{ #category : 'private' }
OTCurrentContextConcurrencyTest >> contextFor: anObject [

	^ OTContext new withValueAt: contextKey put: anObject
]

{ #category : 'private' }
OTCurrentContextConcurrencyTest >> contextTableReport [
	"Answer what the table of current contexts holds once the run is over, read through the protocol of any dictionary: entries of processes that ended, more than one entry for a process, entries their own key does not find, and a size that is not the number of entries."

	| entries keys table |
	table := OTSpan currentContextsByProcess.
	entries := OrderedCollection new.
	table keysAndValuesDo: [ :process :context | entries add: process -> context ].
	keys := entries collect: [ :each | each key ].
	^ Dictionary new
		  at: #tally put: table size;
		  at: #entries put: entries size;
		  at: #stale put: (keys count: [ :each | each isTerminated ]);
		  at: #duplicates put: keys size - keys asIdentitySet size;
		  at: #unreachable put: (entries count: [ :each | (table at: each key ifAbsent: [ nil ]) ~~ each value ]);
		  yourself
]

{ #category : 'running' }
OTCurrentContextConcurrencyTest >> defaultTimeLimit [

	^ 60 seconds
]

{ #category : 'private' }
OTCurrentContextConcurrencyTest >> finalizersWaitingOn: aTable [
	"Answer the processes of the image's finalization that wait for aTable: one would wait in its #removeKey:ifAbsent: from Pharo 11, or in its #finalizeValues in Pharo 10."

	^ Process allInstances select: [ :each |
			  each ~~ Processor activeProcess and: [
					  each isTerminated not and: [
							  each suspendedContext notNil and: [
									  (each suspendedContext findContextSuchThat: [ :context |
										   context receiver == aTable and: [ #( #removeKey:ifAbsent: #finalizeValues ) includes: context selector ] ]) notNil ] ] ] ]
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
	"Run the workers, sleepers, churner and preemptors together and answer what went wrong. The workers get 30 seconds in all to finish."

	| churnerDone deadline done go priorities report sleepersDone timedOut |
	done := Semaphore new.
	go := Semaphore new.
	sleepersDone := Semaphore new.
	churnerDone := Semaphore new.
	priorities := #( 30 35 40 45 ).
	1 to: sleeperCount do: [ :index | self forkSleeper: index waitingOn: go signalling: sleepersDone ].
	self forkChurnerSignalling: churnerDone.
	#( 46 47 48 ) doWithIndex: [ :priority :milliseconds | self forkPreemptorAt: priority every: milliseconds ].
	deadline := Time millisecondClockValue + 30000.
	1 to: workerCount do: [ :index |
			self
				forkWorker: index
				iterations: anInteger
				priority: (priorities at: index \\ priorities size + 1)
				signalling: done ].
	timedOut := self wait: done times: workerCount until: deadline.
	stopping := true.
	sleeperCount timesRepeat: [ go signal ].
	deadline := Time millisecondClockValue + 5000.
	timedOut := timedOut + (self wait: churnerDone times: 1 until: deadline)
	            + (self wait: sleepersDone times: sleeperCount until: deadline).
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
	"A process of higher priority that preempts the one using the table must wait for it, whether it reads, sets or clears its context."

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
				OpenTelemetry currentContext: context.
				OpenTelemetry currentContext: nil.
				finished add: #clear ] forkAt: Processor activePriority + 1 named: 'ot-stress-clear'.
			self assert: finished isEmpty ].
	self assert: finished asSet equals: #( #write #read #clear ) asSet
]

{ #category : 'tests' }
OTCurrentContextConcurrencyTest >> testCopyWaitsWhileAnotherProcessUsesTheTable [
	"A copy of the table is taken while no other process changes it."

	| context copy table |
	context := self contextFor: #copied.
	OpenTelemetry currentContext: context.
	table := OTSpan currentContextsByProcess.
	table critical: [
			[ copy := table copy ] forkAt: Processor activePriority + 1 named: 'ot-stress-copy'.
			self assert: copy isNil ].
	self assert: (copy at: Processor activeProcess ifAbsent: [ nil ]) identicalTo: context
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

{ #category : 'tests' }
OTCurrentContextConcurrencyTest >> testEndedProcessesLeaveNoContextBehind [
	"Processes that end with a context set leave no entry, and so no context, in the table once they are collected, with nothing but the image's own finalization to remove them."

	| contexts ended |
	contexts := WeakArray new: 200.
	ended := Semaphore new.
	1 to: contexts size do: [ :index |
			[
				| context |
				context := self contextFor: index.
				contexts at: index put: context.
				OpenTelemetry currentContext: context.
				ended signal ] forkAt: Processor activePriority + 1 named: 'ot-stress-ended' ].
	self assert: (self wait: ended times: contexts size until: Time millisecondClockValue + 5000) equals: 0.
	self
		assert: (self collectGarbageUntil: [ contexts allSatisfy: [ :each | each isNil ] ])
		description: [ (contexts count: [ :each | each notNil ]) printString , ' contexts of ended processes stayed in the table' ]
]

{ #category : 'tests' }
OTCurrentContextConcurrencyTest >> testFinalizationNeverWaitsForTheTable [
	"The image's finalization removes the entry of a collected process. It must not wait for a process that holds the table, which may be stopped in a debugger or preempted: from Pharo 15 all of the image's finalization would wait behind it, and earlier versions would leave a process blocked for each collection. The entry goes once the table is free again."

	| contexts finalized go table |
	table := OTSpan currentContextsByProcess.
	contexts := WeakArray new: 1.
	go := Semaphore new.
	finalized := OrderedCollection new.
	[
		| context |
		context := self contextFor: #collected.
		contexts at: 1 put: context.
		OpenTelemetry currentContext: context.
		go wait ] forkAt: Processor activePriority + 1 named: 'ot-stress-collected'.
	table critical: [
			go signal.
			Object new toFinalizeSend: #add: to: finalized with: #finalized.
			self
				assert: (self collectGarbageUntil: [ finalized notEmpty ])
				description: 'Finalization elsewhere in the image waited for the table'.
			self assert: (self finalizersWaitingOn: table) isEmpty description: 'Finalization waits for the table' ].
	self
		assert: (self collectGarbageUntil: [ (contexts at: 1) isNil ])
		description: 'The context of a collected process stayed in the table'
]

{ #category : 'tests' }
OTCurrentContextConcurrencyTest >> testTableOfAnEarlierVersionIsCarriedOver [
	"An image that ran an earlier version holds a plain weak dictionary as its table of current contexts, which processes cannot share safely. The table that replaces it keeps its entries."

	| context earlierTable go other otherContext otherRead |
	context := self contextFor: #carriedOver.
	otherContext := self contextFor: #otherCarriedOver.
	go := Semaphore new.
	other := [
		         go wait.
		         otherRead := OpenTelemetry currentContext ] forkAt: Processor activePriority + 1 named: 'ot-stress-other'.
	earlierTable := WeakIdentityKeyDictionary new.
	earlierTable
		at: Processor activeProcess put: context;
		at: other put: otherContext.
	OTClassStateStore valueAt: #otCurrentContextsByProcess forClass: OTSpan put: earlierTable.
	self assert: OpenTelemetry currentContext identicalTo: context.
	go signal.
	self assert: otherRead identicalTo: otherContext.
	self assert: OTSpan currentContextsByProcess class identicalTo: OTSynchronizedWeakIdentityKeyDictionary.
	OpenTelemetry currentContext: nil.
	self assert: OpenTelemetry currentContext isEmpty
]

{ #category : 'private' }
OTCurrentContextConcurrencyTest >> wait: aSemaphore times: anInteger until: aDeadline [
	"Wait for aSemaphore to be signalled anInteger times, until aDeadline in milliseconds at most. Answer how many signals did not come in time."

	| missing |
	missing := anInteger.
	[ missing > 0 and: [ (aSemaphore waitTimeoutMilliseconds: (aDeadline - Time millisecondClockValue max: 0)) not ] ] whileTrue: [
		missing := missing - 1 ].
	^ missing
]
