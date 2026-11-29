"
I am the unwind handler of the traps of OpenTelemetry. When an instrumented method is cut short, by an exception, a non-local return or the termination of its process, I tell the instrumentation as MpDeactivator does, and I also give it the state that its before hook answered for this call.

I find the flags of the trap, and that state, where the traps of OpenTelemetry keep them, which OpenTelemetry owns: the complete flag is the second temporary, and the state of the call and the wasMeta flag are the last two. OTMethodProxy installs me in each trap of the proxies that run hooks.
"
Class {
	#name : 'OTMethodProxyDeactivator',
	#superclass : 'MpDeactivator',
	#category : 'OpenTelemetry-Instrumentation-MethodProxy',
	#package : 'OpenTelemetry-Instrumentation-MethodProxy'
}

{ #category : 'evaluating' }
OTMethodProxyDeactivator >> asContextWithSender: aContext [
	"Inner private support method for evaluation. Do not use unless you know what you're doing.
	As MpDeactivator>>#asContextWithSender:, but run my own #value."

	| method |
	method := self class lookupSelector: #value.
	^ (Context newForMethod: method)
		  setSender: aContext
		  receiver: self
		  method: method
		  closure: nil
		  startpc: method initialPC;
		  privRefresh
]

{ #category : 'private' }
OTMethodProxyDeactivator >> completeIndexIn: aTrap [
	"Answer the index of the complete flag in the context of aTrap: its second temporary."

	^ aTrap numArgs + 2
]

{ #category : 'private' }
OTMethodProxyDeactivator >> stateIndexIn: aTrap [
	"Answer the index of the state of the call in the context of aTrap: the temporary before the wasMeta flag."

	^ aTrap numTemps - 1
]

{ #category : 'private' }
OTMethodProxyDeactivator >> trapContext [
	"Answer the context of the trap that I unwind."

	| context |
	context := thisContext.
	[
		context := context findNextUnwindContextUpTo: nil.
		context method hasPragmaNamed: #trap ] whileFalse.
	^ context
]

{ #category : 'evaluating' }
OTMethodProxyDeactivator >> value [
	"Execution handler for the slow path. An exception, a non-local return or the termination of the process cut the call short.
	Do as MpDeactivator>>#value does, from the flags where the traps of OpenTelemetry keep them, and give the handler the state of the call. When a hook of the call raised, so the exception came from the meta level, give it nil instead, since the after hook already received the state."

	| trapContext trap wasMeta |
	thisProcess shiftLevelUp.
	trapContext := self trapContext.
	trap := trapContext method.
	wasMeta := (trapContext tempAt: (self wasMetaIndexIn: trap)) == true.
	handler aboutToReturnWithReceiver: trapContext receiver arguments: trapContext arguments state: (wasMeta
			 ifTrue: [ nil ]
			 ifFalse: [ trapContext tempAt: (self stateIndexIn: trap) ]).

	thisProcess shiftLevelDown.
	wasMeta ifTrue: [ thisProcess shiftLevelDown ].

	"Mark execution as complete to avoid double execution of the handler."
	trapContext tempAt: (self completeIndexIn: trap) put: true
]

{ #category : 'private' }
OTMethodProxyDeactivator >> wasMetaIndexIn: aTrap [
	"Answer the index of the wasMeta flag in the context of aTrap: its last temporary."

	^ aTrap numTemps
]
