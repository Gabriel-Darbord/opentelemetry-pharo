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

{ #category : 'testing' }
OTMetaLinkInstrumentation class >> hasHookAmong: selectors [
	"Answer whether one of my subclasses implements one of these hooks."

	^ selectors anySatisfy: [ :selector |
			  | implementor |
			  implementor := self classSide whichClassIncludesSelector: selector.
			  implementor notNil and: [ implementor ~= OTMetaLinkInstrumentation class ] ]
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
	What I answer is the state of this call: it is given back to #onMethodExit:withValue:state: and #onMethodException:error:state: for this same call, so keep what this call needs there (a span, a context token) in it rather than in a class-side variable, which every process and every nested call would share."

	^ nil
]

{ #category : 'evaluating' }
OTMetaLinkInstrumentation class >> onMethodException: event error: anException [
	"This method is executed when the instrumented method exits through an unhandled exception.
	The first argument contains the RFMethodOperation plus the data requested in #configure:.
	The second contains the exception raised by the instrumented method."

	
]

{ #category : 'evaluating' }
OTMetaLinkInstrumentation class >> onMethodException: event error: anException state: state [
	"This method is executed when the instrumented method exits through an unhandled exception.
	The first argument contains the RFMethodOperation plus the data requested in #configure:.
	The second contains the exception raised by the instrumented method.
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
	"This method is executed AFTER the instrumented method, whether it returns or exits through an exception.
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

	| state |
	sampler ifNotNil: [ sampler shouldSample ifFalse: [ ^ arguments first value ] ].
	state := self onMethodEnter: arguments.
	^ [ arguments first value ]
		  on: Exception
		  do: [ :error |
				  self onMethodException: arguments error: error state: state.
				  error pass ]
]

{ #category : 'private' }
OTMetaLinkInstrumentation class >> runWithEnterAndExit: arguments [

	| returnValue state |
	sampler ifNotNil: [ sampler shouldSample ifFalse: [ ^ arguments first value ] ].
	state := self onMethodEnter: arguments.
	^ [ returnValue := arguments first value ] ensure: [ self onMethodExit: arguments withValue: returnValue state: state ]
]

{ #category : 'private' }
OTMetaLinkInstrumentation class >> runWithEnterExitAndExceptionHandling: arguments [

	| returnValue state |
	sampler ifNotNil: [ sampler shouldSample ifFalse: [ ^ arguments first value ] ].
	state := self onMethodEnter: arguments.
	^ [
		  [ returnValue := arguments first value ]
			  on: Exception
			  do: [ :error |
					  self onMethodException: arguments error: error state: state.
					  error pass ] ] ensure: [ self onMethodExit: arguments withValue: returnValue state: state ]
]

{ #category : 'private' }
OTMetaLinkInstrumentation class >> runWithExceptionHandling: arguments [

	sampler ifNotNil: [ sampler shouldSample ifFalse: [ ^ arguments first value ] ].
	^ [ arguments first value ]
		  on: Exception
		  do: [ :error |
				  self onMethodException: arguments error: error state: nil.
				  error pass ]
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
	^ [
		  [ returnValue := arguments first value ]
			  on: Exception
			  do: [ :error |
					  self onMethodException: arguments error: error state: nil.
					  error pass ] ] ensure: [ self onMethodExit: arguments withValue: returnValue state: nil ]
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
