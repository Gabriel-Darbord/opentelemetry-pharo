"
I am a test instrumentation whose enter hook does not return anything explicitly, so it answers me, which must not become the state of the call.
"
Class {
	#name : 'OTForgetfulMetaLinkTestInstrumentation',
	#superclass : 'OTStateMetaLinkTestInstrumentation',
	#category : 'OpenTelemetry-Instrumentation-MetaLink-Tests',
	#package : 'OpenTelemetry-Instrumentation-MetaLink-Tests'
}

{ #category : 'evaluating' }
OTForgetfulMetaLinkTestInstrumentation class >> onMethodEnter: event [

	calls add: { #enter }
]
