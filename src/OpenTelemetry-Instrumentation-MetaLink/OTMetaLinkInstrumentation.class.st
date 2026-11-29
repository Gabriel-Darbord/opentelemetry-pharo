"
I am the base class for MetaLink-backed instrumentations.
I derive the MetaLink control flow from the hooks implemented by a concrete instrumentation and provide the runtime entry points for those hooks.
"
Class {
	#name : 'OTMetaLinkInstrumentation',
	#superclass : 'OTInstrumentation',
	#category : 'OpenTelemetry-Instrumentation-MetaLink',
	#package : 'OpenTelemetry-Instrumentation-MetaLink'
}

{ #category : 'private' }
OTMetaLinkInstrumentation class >> enter: arguments [
	"Run the enter hook and answer the state of the call: what the hook answered, or nil when it answered me, as a hook that does not return anything explicitly does."

	| state |
	state := self onMethodEnter: arguments.
	^ state == self
		  ifTrue: [ nil ]
		  ifFalse: [ state ]
]

{ #category : 'testing' }
OTMetaLinkInstrumentation class >> hasMethodEnterHook [

	^ self hasHookAmong: #( #onMethodEnter: )
]

{ #category : 'testing' }
OTMetaLinkInstrumentation class >> hasMethodExceptionHook [

	^ self hasHookAmong: #( #onMethodException:error: #onMethodException:error:state: )
]

{ #category : 'testing' }
OTMetaLinkInstrumentation class >> hasMethodExitHook [

	^ self hasHookAmong: #( #onMethodExit:withValue: #onMethodExit:withValue:state: )
]

{ #category : 'configuring' }
OTMetaLinkInstrumentation class >> installer [

	^ OTMetaLinkInstaller
]

{ #category : 'testing' }
OTMetaLinkInstrumentation class >> isAbstract [

	^ self == OTMetaLinkInstrumentation
]

{ #category : 'configuring' }
OTMetaLinkInstrumentation class >> metalinkControl [

	^ (self usesMethodExitHook or: [ self usesMethodExceptionHook ])
		  ifTrue: [ #instead ]
		  ifFalse: [ #before ]
]

{ #category : 'configuring' }
OTMetaLinkInstrumentation class >> metalinkSelector [

	self usesMethodExitHook ifFalse: [
			self usesMethodExceptionHook ifFalse: [ ^ #runBefore: ].
			self usesMethodEnterHook
				ifTrue: [ ^ #runWithEnterAndExceptionHandling: ]
				ifFalse: [ ^ #runWithExceptionHandling: ] ].
	self usesMethodExceptionHook ifFalse: [
			self usesMethodEnterHook
				ifTrue: [ ^ #runWithEnterAndExit: ]
				ifFalse: [ ^ #runWithExit: ] ].
	self usesMethodEnterHook
		ifTrue: [ ^ #runWithEnterExitAndExceptionHandling: ]
		ifFalse: [ ^ #runWithExitAndExceptionHandling: ]
]

{ #category : 'evaluating' }
OTMetaLinkInstrumentation class >> onMethodEnter: event [
	"This method is executed BEFORE the instrumented method.
	The event contains the RFMethodOperation plus the data requested in #configure:.
	What I answer is the state of this call: it is given back to #onMethodExit:withValue:state: and #onMethodException:error:state: for this same call, so keep what this call needs there (a span, a context token) in it rather than in a class-side variable, which every process and every nested call would share. Answering self, as a method that does not return anything explicitly does, gives no state: the other hooks receive nil."

	^ nil
]

{ #category : 'evaluating' }
OTMetaLinkInstrumentation class >> onMethodException: event error: anException [
	"This method is executed once when an exception cuts the instrumented method short, as the call unwinds, before #onMethodExit:withValue:. An exception that resumes does not run it.
	The first argument contains the RFMethodOperation plus the data requested in #configure:.
	The second contains the exception that cut the call short."

	
]

{ #category : 'evaluating' }
OTMetaLinkInstrumentation class >> onMethodException: event error: anException state: state [
	"This method is executed once when an exception cuts the instrumented method short, as the call unwinds, before #onMethodExit:withValue:state:. An exception that resumes does not run it.
	The first argument contains the RFMethodOperation plus the data requested in #configure:.
	The second contains the exception that cut the call short.
	The third is what #onMethodEnter: answered for this call, or nil without an enter hook.
	By default, run the hook without state."

	self onMethodException: event error: anException
]

{ #category : 'evaluating' }
OTMetaLinkInstrumentation class >> onMethodExit: event withValue: returnValue [
	"This method is executed AFTER the instrumented method.
	The first argument contains the RFMethodOperation plus the data requested in #configure:.
	The second contains the return value of the method."

	
]

{ #category : 'evaluating' }
OTMetaLinkInstrumentation class >> onMethodExit: event withValue: returnValue state: state [
	"This method is executed AFTER the instrumented method, whether it returns or is cut short, by an exception, a non-local return or the termination of its process.
	The first argument contains the RFMethodOperation plus the data requested in #configure:.
	The second contains the return value of the method, nil when it did not return.
	The third is what #onMethodEnter: answered for this call, or nil without an enter hook.
	By default, run the hook without state."

	self onMethodExit: event withValue: returnValue
]

{ #category : 'private' }
OTMetaLinkInstrumentation class >> run: arguments [
	"Compatibility entry point. Installed MetaLinks should use the more specific selectors."

	| selector |
	selector := self metalinkSelector.
	selector = #runBefore: ifTrue: [ ^ self runBefore: arguments ].
	selector = #runWithEnterAndExceptionHandling: ifTrue: [ ^ self runWithEnterAndExceptionHandling: arguments ].
	selector = #runWithExceptionHandling: ifTrue: [ ^ self runWithExceptionHandling: arguments ].
	selector = #runWithEnterAndExit: ifTrue: [ ^ self runWithEnterAndExit: arguments ].
	selector = #runWithExit: ifTrue: [ ^ self runWithExit: arguments ].
	selector = #runWithEnterExitAndExceptionHandling: ifTrue: [ ^ self runWithEnterExitAndExceptionHandling: arguments ].
	selector = #runWithExitAndExceptionHandling: ifTrue: [ ^ self runWithExitAndExceptionHandling: arguments ].
	Error signal: 'Unsupported MetaLink selector: ' , selector printString
]

{ #category : 'private' }
OTMetaLinkInstrumentation class >> runBefore: arguments [

	sampler ifNotNil: [ sampler shouldSample ifFalse: [ ^ self ] ].
	self onMethodEnter: arguments
]

{ #category : 'private' }
OTMetaLinkInstrumentation class >> runWithEnterAndExceptionHandling: arguments [

	sampler ifNotNil: [ sampler shouldSample ifFalse: [ ^ arguments first value ] ].
	^ self valueOf: arguments reportingExceptionsWithState: (self enter: arguments)
]

{ #category : 'private' }
OTMetaLinkInstrumentation class >> runWithEnterAndExit: arguments [

	| returnValue state |
	sampler ifNotNil: [ sampler shouldSample ifFalse: [ ^ arguments first value ] ].
	state := self enter: arguments.
	^ [ returnValue := arguments first value ] ensure: [ self onMethodExit: arguments withValue: returnValue state: state ]
]

{ #category : 'private' }
OTMetaLinkInstrumentation class >> runWithEnterExitAndExceptionHandling: arguments [

	| returnValue state |
	sampler ifNotNil: [ sampler shouldSample ifFalse: [ ^ arguments first value ] ].
	state := self enter: arguments.
	^ [ returnValue := self valueOf: arguments reportingExceptionsWithState: state ] ensure: [
		  self onMethodExit: arguments withValue: returnValue state: state ]
]

{ #category : 'private' }
OTMetaLinkInstrumentation class >> runWithExceptionHandling: arguments [

	sampler ifNotNil: [ sampler shouldSample ifFalse: [ ^ arguments first value ] ].
	^ self valueOf: arguments reportingExceptionsWithState: nil
]

{ #category : 'private' }
OTMetaLinkInstrumentation class >> runWithExit: arguments [

	| returnValue |
	sampler ifNotNil: [ sampler shouldSample ifFalse: [ ^ arguments first value ] ].
	^ [ returnValue := arguments first value ] ensure: [ self onMethodExit: arguments withValue: returnValue state: nil ]
]

{ #category : 'private' }
OTMetaLinkInstrumentation class >> runWithExitAndExceptionHandling: arguments [

	| returnValue |
	sampler ifNotNil: [ sampler shouldSample ifFalse: [ ^ arguments first value ] ].
	^ [ returnValue := self valueOf: arguments reportingExceptionsWithState: nil ] ensure: [
		  self onMethodExit: arguments withValue: returnValue state: nil ]
]

{ #category : 'configuring' }
OTMetaLinkInstrumentation class >> usesMethodEnterHook [

	^ self hasMethodEnterHook
]

{ #category : 'configuring' }
OTMetaLinkInstrumentation class >> usesMethodExceptionHook [

	^ self hasMethodExceptionHook
]

{ #category : 'configuring' }
OTMetaLinkInstrumentation class >> usesMethodExitHook [

	^ self hasMethodExitHook
]

{ #category : 'private' }
OTMetaLinkInstrumentation class >> valueOf: arguments reportingExceptionsWithState: state [
	"Run the instrumented method. When an exception cuts the call short, run the exception hook once, with that exception, while the call unwinds. An exception that resumes does not run it, and its signaller gets the resumption value."

	| exception |
	^ [
		  [ arguments first value ]
			  on: Exception
			  do: [ :error |
					  exception := error.
					  error isResumable
						  ifTrue: [
								  | resumptionValue |
								  resumptionValue := error outer.
								  exception := nil.
								  error resume: resumptionValue ]
						  ifFalse: [ error pass ] ] ] ifCurtailed: [
		  exception ifNotNil: [ self onMethodException: arguments error: exception state: state ] ]
]
