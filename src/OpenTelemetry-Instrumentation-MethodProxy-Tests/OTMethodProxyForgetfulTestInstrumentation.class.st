"
I am a test instrumentation whose before hook does not return anything explicitly, so it answers me, which must not become the state of the call.
"
Class {
	#name : 'OTMethodProxyForgetfulTestInstrumentation',
	#superclass : 'OTMethodProxyStateTestInstrumentation',
	#category : 'OpenTelemetry-Instrumentation-MethodProxy-Tests',
	#package : 'OpenTelemetry-Instrumentation-MethodProxy-Tests'
}

{ #category : 'evaluating' }
OTMethodProxyForgetfulTestInstrumentation class >> beforeExecutionWithReceiver: receiver arguments: arguments [

	self record: #before with: { arguments }
]
