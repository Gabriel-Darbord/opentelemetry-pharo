"
I am the superclass of test instrumentations that record each hook they run, with what it received, so that tests can check which hooks a MethodProxy-backed instrumentation runs and the state of the call each one gets.

I implement no hook myself: each subclass implements the hooks it is about.
"
Class {
	#name : 'OTMethodProxyRecordingTestInstrumentation',
	#superclass : 'OTMethodProxyInstrumentation',
	#classInstVars : [
		'calls'
	],
	#category : 'OpenTelemetry-Instrumentation-MethodProxy-Tests',
	#package : 'OpenTelemetry-Instrumentation-MethodProxy-Tests'
}

{ #category : 'accessing' }
OTMethodProxyRecordingTestInstrumentation class >> calls [
	"Answer the hooks I ran, in order, each as an array: its name, then what it received."

	^ calls
]

{ #category : 'matching' }
OTMethodProxyRecordingTestInstrumentation class >> classMatcher [

	^ OTMatcher name: #OTTestTarget
]

{ #category : 'configuring' }
OTMethodProxyRecordingTestInstrumentation class >> configure: installer [

	self reset
]

{ #category : 'testing' }
OTMethodProxyRecordingTestInstrumentation class >> isAbstract [

	^ self == OTMethodProxyRecordingTestInstrumentation
]

{ #category : 'matching' }
OTMethodProxyRecordingTestInstrumentation class >> methodMatcher [

	^ OTMatcher any
]

{ #category : 'matching' }
OTMethodProxyRecordingTestInstrumentation class >> packageMatcher [

	^ OTMatcher name: #'OpenTelemetry-Instrumentation-Tests'
]

{ #category : 'private' }
OTMethodProxyRecordingTestInstrumentation class >> record: aHookName with: anArray [

	calls add: { aHookName } , anArray
]

{ #category : 'class initialization' }
OTMethodProxyRecordingTestInstrumentation class >> reset [

	super reset.
	calls := OrderedCollection new
]
