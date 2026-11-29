Class {
	#name : 'OTSpanInstrumentationTest',
	#superclass : 'OTAbstractInstrumentationTest',
	#instVars : [
		'currentProcessor'
	],
	#category : 'OpenTelemetry-Instrumentation-MetaLink-Tests',
	#package : 'OpenTelemetry-Instrumentation-MetaLink-Tests'
}

{ #category : 'accessing' }
OTSpanInstrumentationTest >> instrumentation [

	^ OTSpanTestInstrumentation
]

{ #category : 'running' }
OTSpanInstrumentationTest >> setUp [
	"Remember the configured processor."

	super setUp.
	currentProcessor := OTSpanProcessor current.
	OTBatchSpanProcessor new
		exporter: OTNoopSpanExporter new;
		beCurrent
]

{ #category : 'running' }
OTSpanInstrumentationTest >> tearDown [
	"Restore the configured processor."

	currentProcessor beCurrent.
	super tearDown
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testCallInFlightFinishesAfterUninstall [

	self assertCallInFlightFinishesAfterUninstall
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testConcurrentCallsKeepTheirOwnSpans [

	self assertConcurrentCallsKeepTheirOwnSpans
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testDefaultSpanKind [

	target answer.
	self assert: self instrumentation capturedSpan kind equals: OTSpan internal
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testDefaultSpanName [

	target answer.
	self assert: self instrumentation capturedSpan name equals: (OTTestTarget >> #answer) name
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testInstallsExceptionAwareAroundHook [

	| links |
	links := (OTTestTarget >> #answer) ast links select: [ :link | link metaObject == self instrumentation ].
	self assert: links size equals: 1.
	self assert: links first control equals: #instead.
	self assert: links first selector equals: #runWithEnterExitAndExceptionHandling:
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testMethodSenderReificationBuildsAValidAst [

	| node generator |
	node := (OTTestTarget >> #answer) ast.
	generator := HookGenerator new entity: node node: node links: #(  ).
	self assert: (generator genReification: #sender for: MetaLink new) formattedCode equals: 'thisContext sender receiver'
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testNestedSpansOfRecursiveCalls [

	self instrumentation allowNestedSpans.
	self assert: self assertRecursiveCallsNestSpans startedSpans size equals: 4
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testNestedSpansOfUnwoundRecursiveCalls [

	self instrumentation allowNestedSpans.
	self assert: self assertUnwoundRecursiveCallsEndTheirSpans startedSpans size equals: 4
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testRecordException [

	[
		| error span exceptionEvent |
		[ target fail ]
			on: Error
			do: [ :e | error := e ].
		span := self instrumentation capturedSpan.
		exceptionEvent := span events detect: [ :each | each name = 'exception' ].
		self assert: span status equals: OTSpan error.
		self assert: span statusDescription equals: error description.
		self assert: (exceptionEvent attributeAt: 'exception.message') equals: error messageText.
		self assert: (exceptionEvent attributeAt: 'exception.type') equals: error class name asString ]
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testRecordExceptionOnce [
	"The call is cut short by an error, after a notification that resumed: its span records that error, once."

	| error span exceptionEvents |
	[ target failAfterNotifying ]
		on: Error
		do: [ :e | error := e ].
	span := self instrumentation capturedSpan.
	exceptionEvents := span events select: [ :each | each name = 'exception' ].
	self assert: span status equals: OTSpan error.
	self assert: exceptionEvents size equals: 1.
	self assert: (exceptionEvents first attributeAt: 'exception.message') equals: error messageText
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testRecursiveCallsNestSpans [

	self assertRecursiveCallsNestSpans
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testResumedNotificationsLeaveTheSpanAlone [
	"Notifications that nothing handles resume, so the call is not cut short: its span records no exception."

	| span |
	self assert: target answerAfterNotifying equals: 42.
	span := self instrumentation capturedSpan.
	self assert: span status equals: OTSpan ok.
	self assert: (span events noneSatisfy: [ :each | each name = 'exception' ])
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testSpanAttributes [
	"Attributes were created and populated on method enter and exit."

	| attributes |
	target answer.
	attributes := self instrumentation capturedSpan attributes.
	self assert: attributes isNotNil.
	self assert: (attributes includesKey: 'enter').
	self assert: (attributes at: 'enter') equals: #OK.
	self assert: (attributes includesKey: 'exit').
	self assert: (attributes at: 'exit') equals: #OK
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testSpanExists [

	self assert: self instrumentation capturedSpan isNil.
	target answer.
	self assert: self instrumentation capturedSpan class identicalTo: OTSpan
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testSpanLifetime [

	| span |
	target answer.
	span := self instrumentation capturedSpan.
	self assert: span startTime isNotNil.
	self assert: span endTime isNotNil.
	self assert: span startTime <= span endTime
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testSpanStatus [

	target answer.
	self assert: self instrumentation capturedSpan status equals: #OK
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testSpanSuppression [

	| span |
	target suppressedAnswer.
	span := self instrumentation capturedSpan.
	self assert: (span attributes includesKey: 'suppressed')
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testUninstallRemovesHooksBeforeResetting [

	self assertUninstallRemovesHooksBeforeResetting
]

{ #category : 'tests' }
OTSpanInstrumentationTest >> testUnwoundRecursiveCallsEndTheirSpans [

	self assertUnwoundRecursiveCallsEndTheirSpans
]
