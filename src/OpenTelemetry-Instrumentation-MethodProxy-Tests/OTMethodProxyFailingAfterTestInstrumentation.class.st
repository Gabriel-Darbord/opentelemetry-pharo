"
I am a test instrumentation whose after hook raises once it has run, and which also implements the abnormal-exit hook, to check that only one of them receives the state of the call.
"
Class {
	#name : 'OTMethodProxyFailingAfterTestInstrumentation',
	#superclass : 'OTMethodProxyStateTestInstrumentation',
	#category : 'OpenTelemetry-Instrumentation-MethodProxy-Tests',
	#package : 'OpenTelemetry-Instrumentation-MethodProxy-Tests'
}

{ #category : 'evaluating' }
OTMethodProxyFailingAfterTestInstrumentation class >> afterAbortedExecutionWithReceiver: receiver arguments: arguments state: state [

	self record: #aborted with: {
			arguments.
			state }
]

{ #category : 'evaluating' }
OTMethodProxyFailingAfterTestInstrumentation class >> afterExecutionWithReceiver: receiver arguments: arguments returnValue: returnValue state: state [

	super
		afterExecutionWithReceiver: receiver
		arguments: arguments
		returnValue: returnValue
		state: state.
	^ Error signal: 'after hook failed'
]
