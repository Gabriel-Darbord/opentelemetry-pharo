"
I am a test instrumentation with a before hook, which answers a new object as the state of the call, and only the after hook that receives that state: no abnormal-exit hook.
"
Class {
	#name : 'OTMethodProxyStateTestInstrumentation',
	#superclass : 'OTMethodProxyRecordingTestInstrumentation',
	#category : 'OpenTelemetry-Instrumentation-MethodProxy-Tests',
	#package : 'OpenTelemetry-Instrumentation-MethodProxy-Tests'
}

{ #category : 'evaluating' }
OTMethodProxyStateTestInstrumentation class >> afterExecutionWithReceiver: receiver arguments: arguments returnValue: returnValue state: state [

	self record: #after with: {
			arguments.
			returnValue.
			state }.
	^ returnValue
]

{ #category : 'evaluating' }
OTMethodProxyStateTestInstrumentation class >> beforeExecutionWithReceiver: receiver arguments: arguments [

	| state |
	state := Object new.
	self record: #before with: {
			arguments.
			state }.
	^ state
]
