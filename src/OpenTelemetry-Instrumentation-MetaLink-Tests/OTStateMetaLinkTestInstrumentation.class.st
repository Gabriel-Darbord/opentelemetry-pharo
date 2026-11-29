"
I am a test instrumentation that implements only the hooks that receive the state of the call, besides the enter hook, which answers a new object as that state.

I record each hook I run, with the state it received, so that tests can check that each call gets its own state back.
"
Class {
	#name : 'OTStateMetaLinkTestInstrumentation',
	#superclass : 'OTMetaLinkInstrumentation',
	#classInstVars : [
		'calls'
	],
	#category : 'OpenTelemetry-Instrumentation-MetaLink-Tests',
	#package : 'OpenTelemetry-Instrumentation-MetaLink-Tests'
}

{ #category : 'accessing' }
OTStateMetaLinkTestInstrumentation class >> calls [
	"Answer the hooks I ran, in order, each as an array: its name, then what it received."

	^ calls
]

{ #category : 'matching' }
OTStateMetaLinkTestInstrumentation class >> classMatcher [

	^ OTMatcher name: #OTTestTarget
]

{ #category : 'configuring' }
OTStateMetaLinkTestInstrumentation class >> configure: installer [

	self reset
]

{ #category : 'matching' }
OTStateMetaLinkTestInstrumentation class >> methodMatcher [

	^ OTMatcher any
]

{ #category : 'evaluating' }
OTStateMetaLinkTestInstrumentation class >> onMethodEnter: event [

	| state |
	state := Object new.
	calls add: {
			#enter.
			state }.
	^ state
]

{ #category : 'evaluating' }
OTStateMetaLinkTestInstrumentation class >> onMethodException: event error: anException state: state [

	calls add: {
			#exception.
			anException.
			state }
]

{ #category : 'evaluating' }
OTStateMetaLinkTestInstrumentation class >> onMethodExit: event withValue: returnValue state: state [

	calls add: {
			#exit.
			returnValue.
			state }
]

{ #category : 'matching' }
OTStateMetaLinkTestInstrumentation class >> packageMatcher [

	^ OTMatcher name: #'OpenTelemetry-Instrumentation-Tests'
]

{ #category : 'class initialization' }
OTStateMetaLinkTestInstrumentation class >> reset [

	super reset.
	calls := OrderedCollection new
]
