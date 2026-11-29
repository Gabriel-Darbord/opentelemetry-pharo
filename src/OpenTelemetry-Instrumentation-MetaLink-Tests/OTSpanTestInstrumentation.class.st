Class {
	#name : 'OTSpanTestInstrumentation',
	#superclass : 'OTMetaLinkTestInstrumentation',
	#classInstVars : [
		'capturedSpan',
		'onReset'
	],
	#category : 'OpenTelemetry-Instrumentation-MetaLink-Tests',
	#package : 'OpenTelemetry-Instrumentation-MetaLink-Tests'
}

{ #category : 'configuring' }
OTSpanTestInstrumentation class >> allowNestedSpans [
	"Start a span in every call, even nested in another one."

	instrumenter spanSuppressionStrategy: [ :span :kind | false ]
]

{ #category : 'instrumenting' }
OTSpanTestInstrumentation class >> capturedSpan [

	^ capturedSpan
]

{ #category : 'configuring' }
OTSpanTestInstrumentation class >> defineInstrumenter [

	instrumenter := OTInstrumenter forInstrumentationNamed: 'test'.
	instrumenter spanSuppressionStrategy: [ :span :kind | span isNotNil and: [ span isRecording ] ]
]

{ #category : 'private' }
OTSpanTestInstrumentation class >> finishSpan: aSpan markingSuccess: aBoolean [
	"End the span of the call through the call itself rather than through the class-side instrumenter, which uninstalling resets while calls may still be running."

	capturedSpan := aSpan.
	aSpan attributeAt: 'exit' put: #OK.
	(aBoolean and: [ aSpan status = OTSpan unset ]) ifTrue: [ aSpan setStatus: OTSpan ok ].
	aSpan end
]

{ #category : 'evaluating' }
OTSpanTestInstrumentation class >> onMethodEnter: event [
	"Answer the state of this call: the span it started and the token of the context that makes that span current, or nil when the span is suppressed."

	| request span |
	request := event first method.
	(instrumenter shouldStartUnder: OTSpan current request: request) ifFalse: [
			capturedSpan := OTSpan current.
			capturedSpan attributeAt: 'suppressed' put: true.
			^ nil ].
	span := instrumenter startRequest: request.
	capturedSpan := span.
	span attributeAt: 'enter' put: #OK.
	^ span -> (OpenTelemetry attachContext: (OpenTelemetry currentContext withSpan: span))
]

{ #category : 'evaluating' }
OTSpanTestInstrumentation class >> onMethodException: event error: anException state: state [

	state ifNil: [ ^ self ].
	state key setStatus: OTSpan error description: anException description.
	state key recordException: anException
]

{ #category : 'evaluating' }
OTSpanTestInstrumentation class >> onMethodExit: event withValue: returnValue state: state [

	state ifNil: [ ^ self ].
	OpenTelemetry detachContext: state value.
	self finishSpan: state key markingSuccess: true
]

{ #category : 'configuring' }
OTSpanTestInstrumentation class >> onReset: aBlock [
	"Evaluate aBlock whenever I am reset, to see what a call made at that moment does."

	onReset := aBlock
]

{ #category : 'class initialization' }
OTSpanTestInstrumentation class >> reset [

	super reset.
	capturedSpan := nil.
	onReset ifNotNil: [ :action | action value ]
]
