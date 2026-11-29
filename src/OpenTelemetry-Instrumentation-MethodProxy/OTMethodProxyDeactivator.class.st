"
I am the unwind handler of the proxies of OpenTelemetry. When an instrumented method exits through an exception or a non-local return, I tell the instrumentation as MpDeactivator does, and I also give it the state that its before hook answered for this call.

A proxy whose trap keeps that state marks its trap method with the <otCallState> pragma and keeps the state in the temporary that follows the wasMeta flag. OTMethodProxyInstaller makes me the unwind handler of each proxy it installs.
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

{ #category : 'evaluating' }
OTMethodProxyDeactivator >> callStateIn: trapContext [
	"Answer what the before hook answered for the call of trapContext, kept in the temporary that follows the wasMeta flag by traps marked with <otCallState>."

	(trapContext method hasPragmaNamed: #otCallState) ifFalse: [ ^ nil ].
	^ trapContext tempAt: trapContext method numArgs + WasMetaTempVariableIndex + 1
]

{ #category : 'evaluating' }
OTMethodProxyDeactivator >> value [
	"Execution handler for the slow path. An exception or a non local return happened during proxy execution.
	Do as MpDeactivator>>#value does, and also give the handler the state of the call when the trap keeps it."

	| wasMeta trapContext |
	thisProcess shiftLevelUp.
	trapContext := thisContext.
	[
		trapContext := trapContext findNextUnwindContextUpTo: nil.
		trapContext method hasPragmaNamed: #trap ] whileFalse.

	wasMeta := trapContext tempAt: trapContext method numArgs + WasMetaTempVariableIndex.
	handler aboutToReturnWithReceiver: trapContext receiver arguments: trapContext arguments state: (self callStateIn: trapContext).

	thisProcess shiftLevelDown.
	wasMeta ifTrue: [ thisProcess shiftLevelDown ].

	"Mark execution as complete to avoid double execution of the handler."
	trapContext tempAt: trapContext method numArgs + CompleteTempVariableIndex put: true
]
