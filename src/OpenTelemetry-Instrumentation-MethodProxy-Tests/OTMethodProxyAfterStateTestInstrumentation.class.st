"
I am a test instrumentation that implements only the after hook that receives the state of the call.
"
Class {
	#name : 'OTMethodProxyAfterStateTestInstrumentation',
	#superclass : 'OTMethodProxyRecordingTestInstrumentation',
	#category : 'OpenTelemetry-Instrumentation-MethodProxy-Tests',
	#package : 'OpenTelemetry-Instrumentation-MethodProxy-Tests'
}

{ #category : 'evaluating' }
OTMethodProxyAfterStateTestInstrumentation class >> afterExecutionWithReceiver: receiver arguments: arguments returnValue: returnValue state: state [

	self record: #after with: {
			arguments.
			returnValue.
			state }.
	^ returnValue
]
