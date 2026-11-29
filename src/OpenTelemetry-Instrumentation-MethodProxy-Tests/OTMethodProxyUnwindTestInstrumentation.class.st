"
I am a test instrumentation written against the hooks that existed before the state of the call: a before hook, an after hook, and an override of aboutToReturnWithReceiver:arguments:, the unwind hook of MethodProxies.

Tests can choose the proxy that installs me, to check each kind of trap.
"
Class {
	#name : 'OTMethodProxyUnwindTestInstrumentation',
	#superclass : 'OTMethodProxyRecordingTestInstrumentation',
	#classInstVars : [
		'proxyClass'
	],
	#category : 'OpenTelemetry-Instrumentation-MethodProxy-Tests',
	#package : 'OpenTelemetry-Instrumentation-MethodProxy-Tests'
}

{ #category : 'evaluating' }
OTMethodProxyUnwindTestInstrumentation class >> aboutToReturnWithReceiver: receiver arguments: arguments [

	self record: #aboutToReturn with: { arguments }
]

{ #category : 'evaluating' }
OTMethodProxyUnwindTestInstrumentation class >> afterExecutionWithReceiver: receiver arguments: arguments returnValue: returnValue [

	self record: #after with: {
			arguments.
			returnValue }.
	^ returnValue
]

{ #category : 'evaluating' }
OTMethodProxyUnwindTestInstrumentation class >> beforeExecutionWithReceiver: receiver arguments: arguments [

	self record: #before with: { arguments }
]

{ #category : 'configuring' }
OTMethodProxyUnwindTestInstrumentation class >> methodProxyClass [

	^ proxyClass ifNil: [ super methodProxyClass ]
]

{ #category : 'configuring' }
OTMethodProxyUnwindTestInstrumentation class >> proxyClass: aMethodProxyClass [
	"Install me with aMethodProxyClass, or with the proxy my hooks select when nil."

	proxyClass := aMethodProxyClass
]
