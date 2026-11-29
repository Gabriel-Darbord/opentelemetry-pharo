"
I am a test instrumentation that creates spans around instrumented executions.

The MethodProxy span tests use me to assert span naming, kind, status, suppression, and context propagation behavior.
"
Class {
	#name : 'OTMethodProxySpanTestInstrumentation',
	#superclass : 'OTMethodProxyInstrumentation',
	#classInstVars : [
		'capturedSpan',
		'onReset'
	],
	#category : 'OpenTelemetry-Instrumentation-MethodProxy-Tests',
	#package : 'OpenTelemetry-Instrumentation-MethodProxy-Tests'
}

{ #category : 'evaluating' }
OTMethodProxySpanTestInstrumentation class >> afterAbortedExecutionWithReceiver: receiver arguments: arguments state: state [

	state ifNotNil: [
			OpenTelemetry detachContext: state value.
			self finishSpan: state key markingSuccess: false ].
	^ nil
]

{ #category : 'evaluating' }
OTMethodProxySpanTestInstrumentation class >> afterExecutionWithReceiver: receiver arguments: arguments returnValue: returnValue state: state [

	state ifNotNil: [
			OpenTelemetry detachContext: state value.
			self finishSpan: state key markingSuccess: true ].
	^ returnValue
]

{ #category : 'configuring' }
OTMethodProxySpanTestInstrumentation class >> allowNestedSpans [
	"Start a span in every call, even nested in another one."

	instrumenter spanSuppressionStrategy: [ :span :kind | false ]
]

{ #category : 'evaluating' }
OTMethodProxySpanTestInstrumentation class >> beforeExecutionWithReceiver: receiver arguments: arguments [
	"Answer the state of this call: the span it started and the token of the context that makes that span current, or nil when the span is suppressed."

	| request span |
	request := thisContext sender method.
	(instrumenter shouldStartUnder: OTSpan current request: request) ifFalse: [
			capturedSpan := OTSpan current.
			capturedSpan attributeAt: 'suppressed' put: true.
			^ nil ].
	span := instrumenter startRequest: request.
	capturedSpan := span.
	span attributeAt: 'enter' put: #OK.
	^ span -> (OpenTelemetry attachContext: (OpenTelemetry currentContext withSpan: span))
]

{ #category : 'instrumenting' }
OTMethodProxySpanTestInstrumentation class >> capturedSpan [

	^ capturedSpan
]

{ #category : 'matching' }
OTMethodProxySpanTestInstrumentation class >> classMatcher [

	^ OTMatcher name: #OTTestTarget
]

{ #category : 'configuring' }
OTMethodProxySpanTestInstrumentation class >> configure: installer [

	self reset
]

{ #category : 'configuring' }
OTMethodProxySpanTestInstrumentation class >> defineInstrumenter [

	instrumenter := OTInstrumenter forInstrumentationNamed: 'test'.
	instrumenter spanSuppressionStrategy: [ :span :kind | span isNotNil and: [ span isRecording ] ]
]

{ #category : 'private' }
OTMethodProxySpanTestInstrumentation class >> finishSpan: aSpan markingSuccess: aBoolean [
	"End the span of the call through the call itself rather than through the class-side instrumenter, which uninstalling resets while calls may still be running."

	capturedSpan := aSpan.
	aSpan attributeAt: 'exit' put: #OK.
	(aBoolean and: [ aSpan status = OTSpan unset ]) ifTrue: [ aSpan setStatus: OTSpan ok ].
	aSpan end
]

{ #category : 'matching' }
OTMethodProxySpanTestInstrumentation class >> methodMatcher [

	^ OTMatcher any
]

{ #category : 'configuring' }
OTMethodProxySpanTestInstrumentation class >> onReset: aBlock [
	"Evaluate aBlock whenever I am reset, to see what a call made at that moment does."

	onReset := aBlock
]

{ #category : 'matching' }
OTMethodProxySpanTestInstrumentation class >> packageMatcher [

	^ OTMatcher name: #'OpenTelemetry-Instrumentation-Tests'
]

{ #category : 'class initialization' }
OTMethodProxySpanTestInstrumentation class >> reset [

	super reset.
	capturedSpan := nil.
	onReset ifNotNil: [ :action | action value ]
]
