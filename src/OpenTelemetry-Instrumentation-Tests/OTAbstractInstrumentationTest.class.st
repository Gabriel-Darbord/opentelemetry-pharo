Class {
	#name : 'OTAbstractInstrumentationTest',
	#superclass : 'TestCase',
	#instVars : [
		'target'
	],
	#category : 'OpenTelemetry-Instrumentation-Tests',
	#package : 'OpenTelemetry-Instrumentation-Tests'
}

{ #category : 'asserting' }
OTAbstractInstrumentationTest >> assertCallInFlightFinishesAfterUninstall [
	"A call that is inside the instrumented method when the instrumentation is uninstalled ends its own span and gets its context back once it returns, without raising into the application."

	| done recorder result semaphore |
	recorder := OTRecordingSpanProcessor new.
	recorder beCurrent.
	semaphore := Semaphore new.
	done := Semaphore new.
	[
		result := [ (target spanAfterWaitingOn: semaphore) -> OpenTelemetry currentContext isEmpty ]
			          on: Error
			          do: [ :error | error ].
		done signal ] forkAt: Processor activePriority + 1 named: 'ot-instrumented-call'.
	"The call now waits inside the instrumented method."
	self instrumentation uninstall.
	semaphore signal.
	self deny: (done waitTimeoutMilliseconds: 5000).
	self assert: (result isKindOf: Association) description: [ result printString ].
	self assert: result key hasEnded.
	self assert: result value.
	self assert: recorder endedSpans asArray equals: { result key }
]

{ #category : 'asserting' }
OTAbstractInstrumentationTest >> assertConcurrentCallsKeepTheirOwnSpans [
	"Two processes inside the same instrumented method at once each end their own span and get their own context back."

	| done recorder results semaphores |
	recorder := OTRecordingSpanProcessor new.
	recorder beCurrent.
	semaphores := Array with: Semaphore new with: Semaphore new.
	results := Array new: 2.
	done := Semaphore new.
	1 to: 2 do: [ :index |
			[
				| span |
				span := target spanAfterWaitingOn: (semaphores at: index).
				results at: index put: span -> OpenTelemetry currentContext isEmpty.
				done signal ] forkAt: Processor activePriority + 1 named: 'ot-instrumented-call' ].
	"Both processes are now waiting inside the instrumented method. Let the first one out first."
	semaphores do: [ :each | each signal ].
	2 timesRepeat: [ self deny: (done waitTimeoutMilliseconds: 5000) ].
	self deny: results first key identicalTo: results last key.
	results do: [ :each |
			self assert: each key hasEnded.
			self assert: each value ].
	self assert: recorder endedSpans asIdentitySet equals: (results collect: [ :each | each key ]) asIdentitySet.
	self assert: recorder endedSpans size equals: 2
]

{ #category : 'asserting' }
OTAbstractInstrumentationTest >> assertRecursiveCallsNestSpans [
	"Nested calls of an instrumented method leave the caller's span current and running until the caller returns, whether they start spans of their own or are suppressed. Each started span ends once, and the context is restored afterwards."

	| levels recorder |
	recorder := OTRecordingSpanProcessor new.
	recorder beCurrent.
	levels := target recurse: 3.
	self assert: levels size equals: 4.
	self deny: recorder startedSpans isEmpty.
	levels do: [ :each |
			self assert: (recorder startedSpans includes: each first).
			self assert: each second identicalTo: each first.
			self deny: each third ].
	2 to: recorder startedSpans size do: [ :index |
		self assert: (recorder startedSpans at: index) parentSpanContext equals: (recorder startedSpans at: index - 1) spanContext ].
	self assert: (recorder startedSpans allSatisfy: [ :each | each hasEnded ]).
	self assert: recorder endedSpans asIdentitySet equals: recorder startedSpans asIdentitySet.
	self assert: recorder endedSpans size equals: recorder startedSpans size.
	self assert: OpenTelemetry currentContext isEmpty.
	^ recorder
]

{ #category : 'asserting' }
OTAbstractInstrumentationTest >> assertUninstallRemovesHooksBeforeResetting [
	"Uninstalling resets the instrumentation only once no call can run its hooks anymore: a call made while it resets runs without them."

	| value |
	self instrumentation onReset: [ value := target answer ].
	[ self instrumentation uninstall ] ensure: [ self instrumentation onReset: nil ].
	self assert: value equals: 42
]

{ #category : 'asserting' }
OTAbstractInstrumentationTest >> assertUnwoundRecursiveCallsEndTheirSpans [
	"When an error unwinds nested calls of an instrumented method, each call ends its own span, once, and the context is restored."

	| recorder |
	recorder := OTRecordingSpanProcessor new.
	recorder beCurrent.
	self should: [ target failAfterRecursing: 3 ] raise: Error.
	self deny: recorder startedSpans isEmpty.
	self assert: (recorder startedSpans allSatisfy: [ :each | each hasEnded ]).
	self assert: recorder endedSpans asIdentitySet equals: recorder startedSpans asIdentitySet.
	self assert: recorder endedSpans size equals: recorder startedSpans size.
	self assert: OpenTelemetry currentContext isEmpty.
	^ recorder
]

{ #category : 'accessing' }
OTAbstractInstrumentationTest >> instrumentation [

	self subclassResponsibility
]

{ #category : 'running' }
OTAbstractInstrumentationTest >> setUp [

	super setUp.
	self instrumentation install.
	target := OTTestTarget new
]

{ #category : 'running' }
OTAbstractInstrumentationTest >> tearDown [

	[
		self instrumentation uninstall.
		OpenTelemetry resetCurrentContext.
		OTTracerProvider current: nil.
		OTSpanProcessor current: nil.
		OTSpanExporter current: nil.
		OTTextMapPropagator reset.
		OTSpan reset ] ensure: [ super tearDown ]
]
