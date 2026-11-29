"
I am the base class for MethodProxy-backed instrumentations.

I decide which proxy shape is needed from the hooks implemented by a concrete instrumentation, and I define the default before, after, and abnormal-exit lifecycle hooks used by that backend.
"
Class {
	#name : 'OTMethodProxyInstrumentation',
	#superclass : 'OTInstrumentation',
	#category : 'OpenTelemetry-Instrumentation-MethodProxy',
	#package : 'OpenTelemetry-Instrumentation-MethodProxy'
}

{ #category : 'evaluating' }
OTMethodProxyInstrumentation class >> aboutToReturnWithReceiver: receiver arguments: arguments [
	"The unwind hook of MethodProxies, for abnormal exits and non-local returns. The proxies of OpenTelemetry run #aboutToReturnWithReceiver:arguments:state: instead, which runs me when a subclass overrides me.
	By default, run the abnormal-exit hook."

	^ self afterAbortedExecutionWithReceiver: receiver arguments: arguments
]

{ #category : 'evaluating' }
OTMethodProxyInstrumentation class >> aboutToReturnWithReceiver: receiver arguments: arguments state: state [
	"The proxies of OpenTelemetry invoke this hook during stack unwind, when a call is cut short by an exception, a non-local return or the termination of its process, with what #beforeExecutionWithReceiver:arguments: answered for this call.
	By default, run #aboutToReturnWithReceiver:arguments: when a subclass overrides it, and otherwise the abnormal-exit hook, so that subclasses can distinguish unwind handling from normal returns."

	(self hasHookAmong: #( #aboutToReturnWithReceiver:arguments: )) ifTrue: [
		^ self aboutToReturnWithReceiver: receiver arguments: arguments ].
	^ self afterAbortedExecutionWithReceiver: receiver arguments: arguments state: state
]

{ #category : 'evaluating' }
OTMethodProxyInstrumentation class >> afterAbortedExecutionWithReceiver: receiver arguments: arguments [
	"By default, preserve the legacy behavior and run the regular after-hook with a nil return value."

	^ self afterExecutionWithReceiver: receiver arguments: arguments returnValue: nil
]

{ #category : 'evaluating' }
OTMethodProxyInstrumentation class >> afterAbortedExecutionWithReceiver: receiver arguments: arguments state: state [
	"This method is executed when the instrumented method is cut short, by an exception, a non-local return or the termination of its process.
	state is what #beforeExecutionWithReceiver:arguments: answered for this call, or nil without a before hook, or when the before or after hook itself raised.
	By default, run #afterAbortedExecutionWithReceiver:arguments: when a subclass overrides it, and otherwise the after hook with a nil return value."

	(self hasHookAmong: #( #afterAbortedExecutionWithReceiver:arguments: )) ifTrue: [
		^ self afterAbortedExecutionWithReceiver: receiver arguments: arguments ].
	^ self
		  afterExecutionWithReceiver: receiver
		  arguments: arguments
		  returnValue: nil
		  state: state
]

{ #category : 'evaluating' }
OTMethodProxyInstrumentation class >> afterExecutionWithReceiver: receiver arguments: arguments returnValue: returnValue [
	"This method is executed AFTER the instrumented method.
	The return value of the instrumented method is the return value of this method."

	^ returnValue
]

{ #category : 'evaluating' }
OTMethodProxyInstrumentation class >> afterExecutionWithReceiver: receiver arguments: arguments returnValue: returnValue state: state [
	"This method is executed AFTER the instrumented method.
	state is what #beforeExecutionWithReceiver:arguments: answered for this call, or nil without a before hook.
	The return value of the instrumented method is the return value of this method.
	By default, run the hook without state."

	^ self afterExecutionWithReceiver: receiver arguments: arguments returnValue: returnValue
]

{ #category : 'evaluating' }
OTMethodProxyInstrumentation class >> beforeExecutionWithReceiver: receiver arguments: arguments [
	"This method is executed BEFORE the instrumented method.
	What I answer is the state of this call: it is given back to #afterExecutionWithReceiver:arguments:returnValue:state: and #afterAbortedExecutionWithReceiver:arguments:state: for this same call, so keep what this call needs there (a span, a context token) in it rather than in a class-side variable, which every process and every nested call would share. Answering self, as a method that does not return anything explicitly does, gives no state: the other hooks receive nil."

	^ nil
]

{ #category : 'testing' }
OTMethodProxyInstrumentation class >> hasAbortedHook [

	^ self hasHookAmong: #( #afterAbortedExecutionWithReceiver:arguments: #afterAbortedExecutionWithReceiver:arguments:state:
		     #aboutToReturnWithReceiver:arguments: #aboutToReturnWithReceiver:arguments:state: )
]

{ #category : 'testing' }
OTMethodProxyInstrumentation class >> hasAfterHook [

	^ self hasHookAmong:
		  #( #afterExecutionWithReceiver:arguments:returnValue: #afterExecutionWithReceiver:arguments:returnValue:state: )
]

{ #category : 'testing' }
OTMethodProxyInstrumentation class >> hasBeforeHook [

	^ self hasHookAmong: #( #beforeExecutionWithReceiver:arguments: )
]

{ #category : 'configuring' }
OTMethodProxyInstrumentation class >> installer [

	^ OTMethodProxyInstaller
]

{ #category : 'testing' }
OTMethodProxyInstrumentation class >> isAbstract [

	^ self == OTMethodProxyInstrumentation
]

{ #category : 'configuring' }
OTMethodProxyInstrumentation class >> methodProxyClass [

	self usesAfterHook ifTrue: [
			^ self usesBeforeHook
				  ifTrue: [ OTMethodProxyBeforeAfter ]
				  ifFalse: [ OTMethodProxyAfter ] ].
	^ self usesBeforeHook
		  ifTrue: [ OTMethodProxyBefore ]
		  ifFalse: [ OTMethodProxyPassThrough ]
]

{ #category : 'configuring' }
OTMethodProxyInstrumentation class >> usesAbortedHook [

	^ self hasAbortedHook
]

{ #category : 'configuring' }
OTMethodProxyInstrumentation class >> usesAfterHook [

	^ self hasAfterHook
]

{ #category : 'configuring' }
OTMethodProxyInstrumentation class >> usesBeforeHook [

	^ self hasBeforeHook
]
