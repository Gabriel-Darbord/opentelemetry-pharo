"
I am the MethodProxy trap used when an instrumentation needs both a before and an after hook.

I run the before hook, the original method, then the after hook, like MpMethodProxy, and I keep what the before hook answered in a temporary of my trap, so that the after hook, or the abnormal-exit hook during an unwind, receives the state of this very call.
"
Class {
	#name : 'OTMethodProxyBeforeAfter',
	#superclass : 'OTMethodProxy',
	#category : 'OpenTelemetry-Instrumentation-MethodProxy',
	#package : 'OpenTelemetry-Instrumentation-MethodProxy'
}

{ #category : 'evaluating' }
OTMethodProxyBeforeAfter class >> prototypeTrap [
	"The unwind handler should be the first temp.
	The complete flag should be the second temp.
	The state of the call and the wasMeta flag should be the last two temps, where OTMethodProxyDeactivator looks for them.
	A before hook that answers the handler itself, as one that does not return anything explicitly does, gives no state."

	<trap>
	<debuggerCompleteToSender>
	<primitive: 198>
	| deactivator complete result process state wasMeta |
	ENABLED ifFalse: [ ^ self originalMessage ].
	process := Processor activeProcess.
	process isMeta ifTrue: [ ^ self originalMessage ].
	deactivator := #slowdeactivator.
	process shiftLevelUp.
	wasMeta := true.
	state := #handler beforeExecutionWithReceiver: self arguments: #argumentList.
	state == #handler ifTrue: [ state := nil ].
	process shiftLevelDown.
	wasMeta := false.
	result := self originalMessage.
	process shiftLevelUp.
	wasMeta := true.
	result := #handler
		          afterExecutionWithReceiver: self
		          arguments: #argumentList
		          returnValue: result
		          state: state.
	process shiftLevelDown.
	wasMeta := false.
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBeforeAfter class >> trapMethod [
	"The unwind handler should be the first temp.
	The complete flag should be the second temp.
	The state of the call and the wasMeta flag should be the last two temps, where OTMethodProxyDeactivator looks for them.
	A before hook that answers the handler itself, as one that does not return anything explicitly does, gives no state."

	<trap>
	<debuggerCompleteToSender>
	<primitive: 198>
	| deactivator complete result process state wasMeta |
	ENABLED ifFalse: [ ^ self trapMethod ].
	process := Processor activeProcess.
	process isMeta ifTrue: [ ^ self trapMethod ].
	deactivator := #slowdeactivator.
	process shiftLevelUp.
	wasMeta := true.
	state := #handler beforeExecutionWithReceiver: self arguments: {  }.
	state == #handler ifTrue: [ state := nil ].
	process shiftLevelDown.
	wasMeta := false.
	result := self trapMethod.
	process shiftLevelUp.
	wasMeta := true.
	result := #handler
		          afterExecutionWithReceiver: self
		          arguments: {  }
		          returnValue: result
		          state: state.
	process shiftLevelDown.
	wasMeta := false.
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBeforeAfter class >> trapMethodwith: arg1 [
	"The unwind handler should be the first temp.
	The complete flag should be the second temp.
	The state of the call and the wasMeta flag should be the last two temps, where OTMethodProxyDeactivator looks for them.
	A before hook that answers the handler itself, as one that does not return anything explicitly does, gives no state."

	<trap>
	<debuggerCompleteToSender>
	<primitive: 198>
	| deactivator complete result process state wasMeta |
	ENABLED ifFalse: [ ^ self trapMethodwith: arg1 ].
	process := Processor activeProcess.
	process isMeta ifTrue: [ ^ self trapMethodwith: arg1 ].
	deactivator := #slowdeactivator.
	process shiftLevelUp.
	wasMeta := true.
	state := #handler beforeExecutionWithReceiver: self arguments: { arg1 }.
	state == #handler ifTrue: [ state := nil ].
	process shiftLevelDown.
	wasMeta := false.
	result := self trapMethodwith: arg1.
	process shiftLevelUp.
	wasMeta := true.
	result := #handler
		          afterExecutionWithReceiver: self
		          arguments: { arg1 }
		          returnValue: result
		          state: state.
	process shiftLevelDown.
	wasMeta := false.
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBeforeAfter class >> trapMethodwith: arg1 with: arg2 [
	"The unwind handler should be the first temp.
	The complete flag should be the second temp.
	The state of the call and the wasMeta flag should be the last two temps, where OTMethodProxyDeactivator looks for them.
	A before hook that answers the handler itself, as one that does not return anything explicitly does, gives no state."

	<trap>
	<debuggerCompleteToSender>
	<primitive: 198>
	| deactivator complete result process state wasMeta |
	ENABLED ifFalse: [ ^ self trapMethodwith: arg1 with: arg2 ].
	process := Processor activeProcess.
	process isMeta ifTrue: [ ^ self trapMethodwith: arg1 with: arg2 ].
	deactivator := #slowdeactivator.
	process shiftLevelUp.
	wasMeta := true.
	state := #handler beforeExecutionWithReceiver: self arguments: {
			         arg1.
			         arg2 }.
	state == #handler ifTrue: [ state := nil ].
	process shiftLevelDown.
	wasMeta := false.
	result := self trapMethodwith: arg1 with: arg2.
	process shiftLevelUp.
	wasMeta := true.
	result := #handler
		          afterExecutionWithReceiver: self
		          arguments: {
				          arg1.
				          arg2 }
		          returnValue: result
		          state: state.
	process shiftLevelDown.
	wasMeta := false.
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBeforeAfter class >> trapMethodwith: arg1 with: arg2 with: arg3 [
	"The unwind handler should be the first temp.
	The complete flag should be the second temp.
	The state of the call and the wasMeta flag should be the last two temps, where OTMethodProxyDeactivator looks for them.
	A before hook that answers the handler itself, as one that does not return anything explicitly does, gives no state."

	<trap>
	<debuggerCompleteToSender>
	<primitive: 198>
	| deactivator complete result process state wasMeta |
	ENABLED ifFalse: [ ^ self trapMethodwith: arg1 with: arg2 with: arg3 ].
	process := Processor activeProcess.
	process isMeta ifTrue: [ ^ self trapMethodwith: arg1 with: arg2 with: arg3 ].
	deactivator := #slowdeactivator.
	process shiftLevelUp.
	wasMeta := true.
	state := #handler beforeExecutionWithReceiver: self arguments: {
			         arg1.
			         arg2.
			         arg3 }.
	state == #handler ifTrue: [ state := nil ].
	process shiftLevelDown.
	wasMeta := false.
	result := self trapMethodwith: arg1 with: arg2 with: arg3.
	process shiftLevelUp.
	wasMeta := true.
	result := #handler
		          afterExecutionWithReceiver: self
		          arguments: {
				          arg1.
				          arg2.
				          arg3 }
		          returnValue: result
		          state: state.
	process shiftLevelDown.
	wasMeta := false.
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBeforeAfter class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 [
	"The unwind handler should be the first temp.
	The complete flag should be the second temp.
	The state of the call and the wasMeta flag should be the last two temps, where OTMethodProxyDeactivator looks for them.
	A before hook that answers the handler itself, as one that does not return anything explicitly does, gives no state."

	<trap>
	<debuggerCompleteToSender>
	<primitive: 198>
	| deactivator complete result process state wasMeta |
	ENABLED ifFalse: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4 ].
	process := Processor activeProcess.
	process isMeta ifTrue: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4 ].
	deactivator := #slowdeactivator.
	process shiftLevelUp.
	wasMeta := true.
	state := #handler beforeExecutionWithReceiver: self arguments: {
			         arg1.
			         arg2.
			         arg3.
			         arg4 }.
	state == #handler ifTrue: [ state := nil ].
	process shiftLevelDown.
	wasMeta := false.
	result := self
		          trapMethodwith: arg1
		          with: arg2
		          with: arg3
		          with: arg4.
	process shiftLevelUp.
	wasMeta := true.
	result := #handler
		          afterExecutionWithReceiver: self
		          arguments: {
				          arg1.
				          arg2.
				          arg3.
				          arg4 }
		          returnValue: result
		          state: state.
	process shiftLevelDown.
	wasMeta := false.
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBeforeAfter class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 [
	"The unwind handler should be the first temp.
	The complete flag should be the second temp.
	The state of the call and the wasMeta flag should be the last two temps, where OTMethodProxyDeactivator looks for them.
	A before hook that answers the handler itself, as one that does not return anything explicitly does, gives no state."

	<trap>
	<debuggerCompleteToSender>
	<primitive: 198>
	| deactivator complete result process state wasMeta |
	ENABLED ifFalse: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5 ].
	process := Processor activeProcess.
	process isMeta ifTrue: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5 ].
	deactivator := #slowdeactivator.
	process shiftLevelUp.
	wasMeta := true.
	state := #handler beforeExecutionWithReceiver: self arguments: {
			         arg1.
			         arg2.
			         arg3.
			         arg4.
			         arg5 }.
	state == #handler ifTrue: [ state := nil ].
	process shiftLevelDown.
	wasMeta := false.
	result := self
		          trapMethodwith: arg1
		          with: arg2
		          with: arg3
		          with: arg4
		          with: arg5.
	process shiftLevelUp.
	wasMeta := true.
	result := #handler
		          afterExecutionWithReceiver: self
		          arguments: {
				          arg1.
				          arg2.
				          arg3.
				          arg4.
				          arg5 }
		          returnValue: result
		          state: state.
	process shiftLevelDown.
	wasMeta := false.
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBeforeAfter class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 [
	"The unwind handler should be the first temp.
	The complete flag should be the second temp.
	The state of the call and the wasMeta flag should be the last two temps, where OTMethodProxyDeactivator looks for them.
	A before hook that answers the handler itself, as one that does not return anything explicitly does, gives no state."

	<trap>
	<debuggerCompleteToSender>
	<primitive: 198>
	| deactivator complete result process state wasMeta |
	ENABLED ifFalse: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6 ].
	process := Processor activeProcess.
	process isMeta ifTrue: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6 ].
	deactivator := #slowdeactivator.
	process shiftLevelUp.
	wasMeta := true.
	state := #handler beforeExecutionWithReceiver: self arguments: {
			         arg1.
			         arg2.
			         arg3.
			         arg4.
			         arg5.
			         arg6 }.
	state == #handler ifTrue: [ state := nil ].
	process shiftLevelDown.
	wasMeta := false.
	result := self
		          trapMethodwith: arg1
		          with: arg2
		          with: arg3
		          with: arg4
		          with: arg5
		          with: arg6.
	process shiftLevelUp.
	wasMeta := true.
	result := #handler
		          afterExecutionWithReceiver: self
		          arguments: {
				          arg1.
				          arg2.
				          arg3.
				          arg4.
				          arg5.
				          arg6 }
		          returnValue: result
		          state: state.
	process shiftLevelDown.
	wasMeta := false.
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBeforeAfter class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 [
	"The unwind handler should be the first temp.
	The complete flag should be the second temp.
	The state of the call and the wasMeta flag should be the last two temps, where OTMethodProxyDeactivator looks for them.
	A before hook that answers the handler itself, as one that does not return anything explicitly does, gives no state."

	<trap>
	<debuggerCompleteToSender>
	<primitive: 198>
	| deactivator complete result process state wasMeta |
	ENABLED ifFalse: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7 ].
	process := Processor activeProcess.
	process isMeta ifTrue: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7 ].
	deactivator := #slowdeactivator.
	process shiftLevelUp.
	wasMeta := true.
	state := #handler beforeExecutionWithReceiver: self arguments: {
			         arg1.
			         arg2.
			         arg3.
			         arg4.
			         arg5.
			         arg6.
			         arg7 }.
	state == #handler ifTrue: [ state := nil ].
	process shiftLevelDown.
	wasMeta := false.
	result := self
		          trapMethodwith: arg1
		          with: arg2
		          with: arg3
		          with: arg4
		          with: arg5
		          with: arg6
		          with: arg7.
	process shiftLevelUp.
	wasMeta := true.
	result := #handler
		          afterExecutionWithReceiver: self
		          arguments: {
				          arg1.
				          arg2.
				          arg3.
				          arg4.
				          arg5.
				          arg6.
				          arg7 }
		          returnValue: result
		          state: state.
	process shiftLevelDown.
	wasMeta := false.
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBeforeAfter class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 with: arg8 [
	"The unwind handler should be the first temp.
	The complete flag should be the second temp.
	The state of the call and the wasMeta flag should be the last two temps, where OTMethodProxyDeactivator looks for them.
	A before hook that answers the handler itself, as one that does not return anything explicitly does, gives no state."

	<trap>
	<debuggerCompleteToSender>
	<primitive: 198>
	| deactivator complete result process state wasMeta |
	ENABLED ifFalse: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7
				  with: arg8 ].
	process := Processor activeProcess.
	process isMeta ifTrue: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7
				  with: arg8 ].
	deactivator := #slowdeactivator.
	process shiftLevelUp.
	wasMeta := true.
	state := #handler beforeExecutionWithReceiver: self arguments: {
			         arg1.
			         arg2.
			         arg3.
			         arg4.
			         arg5.
			         arg6.
			         arg7.
			         arg8 }.
	state == #handler ifTrue: [ state := nil ].
	process shiftLevelDown.
	wasMeta := false.
	result := self
		          trapMethodwith: arg1
		          with: arg2
		          with: arg3
		          with: arg4
		          with: arg5
		          with: arg6
		          with: arg7
		          with: arg8.
	process shiftLevelUp.
	wasMeta := true.
	result := #handler
		          afterExecutionWithReceiver: self
		          arguments: {
				          arg1.
				          arg2.
				          arg3.
				          arg4.
				          arg5.
				          arg6.
				          arg7.
				          arg8 }
		          returnValue: result
		          state: state.
	process shiftLevelDown.
	wasMeta := false.
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBeforeAfter class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 with: arg8 with: arg9 [
	"The unwind handler should be the first temp.
	The complete flag should be the second temp.
	The state of the call and the wasMeta flag should be the last two temps, where OTMethodProxyDeactivator looks for them.
	A before hook that answers the handler itself, as one that does not return anything explicitly does, gives no state."

	<trap>
	<debuggerCompleteToSender>
	<primitive: 198>
	| deactivator complete result process state wasMeta |
	ENABLED ifFalse: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7
				  with: arg8
				  with: arg9 ].
	process := Processor activeProcess.
	process isMeta ifTrue: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7
				  with: arg8
				  with: arg9 ].
	deactivator := #slowdeactivator.
	process shiftLevelUp.
	wasMeta := true.
	state := #handler beforeExecutionWithReceiver: self arguments: {
			         arg1.
			         arg2.
			         arg3.
			         arg4.
			         arg5.
			         arg6.
			         arg7.
			         arg8.
			         arg9 }.
	state == #handler ifTrue: [ state := nil ].
	process shiftLevelDown.
	wasMeta := false.
	result := self
		          trapMethodwith: arg1
		          with: arg2
		          with: arg3
		          with: arg4
		          with: arg5
		          with: arg6
		          with: arg7
		          with: arg8
		          with: arg9.
	process shiftLevelUp.
	wasMeta := true.
	result := #handler
		          afterExecutionWithReceiver: self
		          arguments: {
				          arg1.
				          arg2.
				          arg3.
				          arg4.
				          arg5.
				          arg6.
				          arg7.
				          arg8.
				          arg9 }
		          returnValue: result
		          state: state.
	process shiftLevelDown.
	wasMeta := false.
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBeforeAfter class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 with: arg8 with: arg9 with: arg10 [
	"The unwind handler should be the first temp.
	The complete flag should be the second temp.
	The state of the call and the wasMeta flag should be the last two temps, where OTMethodProxyDeactivator looks for them.
	A before hook that answers the handler itself, as one that does not return anything explicitly does, gives no state."

	<trap>
	<debuggerCompleteToSender>
	<primitive: 198>
	| deactivator complete result process state wasMeta |
	ENABLED ifFalse: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7
				  with: arg8
				  with: arg9
				  with: arg10 ].
	process := Processor activeProcess.
	process isMeta ifTrue: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7
				  with: arg8
				  with: arg9
				  with: arg10 ].
	deactivator := #slowdeactivator.
	process shiftLevelUp.
	wasMeta := true.
	state := #handler beforeExecutionWithReceiver: self arguments: {
			         arg1.
			         arg2.
			         arg3.
			         arg4.
			         arg5.
			         arg6.
			         arg7.
			         arg8.
			         arg9.
			         arg10 }.
	state == #handler ifTrue: [ state := nil ].
	process shiftLevelDown.
	wasMeta := false.
	result := self
		          trapMethodwith: arg1
		          with: arg2
		          with: arg3
		          with: arg4
		          with: arg5
		          with: arg6
		          with: arg7
		          with: arg8
		          with: arg9
		          with: arg10.
	process shiftLevelUp.
	wasMeta := true.
	result := #handler
		          afterExecutionWithReceiver: self
		          arguments: {
				          arg1.
				          arg2.
				          arg3.
				          arg4.
				          arg5.
				          arg6.
				          arg7.
				          arg8.
				          arg9.
				          arg10 }
		          returnValue: result
		          state: state.
	process shiftLevelDown.
	wasMeta := false.
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBeforeAfter class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 with: arg8 with: arg9 with: arg10 with: arg11 [
	"The unwind handler should be the first temp.
	The complete flag should be the second temp.
	The state of the call and the wasMeta flag should be the last two temps, where OTMethodProxyDeactivator looks for them.
	A before hook that answers the handler itself, as one that does not return anything explicitly does, gives no state."

	<trap>
	<debuggerCompleteToSender>
	<primitive: 198>
	| deactivator complete result process state wasMeta |
	ENABLED ifFalse: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7
				  with: arg8
				  with: arg9
				  with: arg10
				  with: arg11 ].
	process := Processor activeProcess.
	process isMeta ifTrue: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7
				  with: arg8
				  with: arg9
				  with: arg10
				  with: arg11 ].
	deactivator := #slowdeactivator.
	process shiftLevelUp.
	wasMeta := true.
	state := #handler beforeExecutionWithReceiver: self arguments: {
			         arg1.
			         arg2.
			         arg3.
			         arg4.
			         arg5.
			         arg6.
			         arg7.
			         arg8.
			         arg9.
			         arg10.
			         arg11 }.
	state == #handler ifTrue: [ state := nil ].
	process shiftLevelDown.
	wasMeta := false.
	result := self
		          trapMethodwith: arg1
		          with: arg2
		          with: arg3
		          with: arg4
		          with: arg5
		          with: arg6
		          with: arg7
		          with: arg8
		          with: arg9
		          with: arg10
		          with: arg11.
	process shiftLevelUp.
	wasMeta := true.
	result := #handler
		          afterExecutionWithReceiver: self
		          arguments: {
				          arg1.
				          arg2.
				          arg3.
				          arg4.
				          arg5.
				          arg6.
				          arg7.
				          arg8.
				          arg9.
				          arg10.
				          arg11 }
		          returnValue: result
		          state: state.
	process shiftLevelDown.
	wasMeta := false.
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBeforeAfter class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 with: arg8 with: arg9 with: arg10 with: arg11 with: arg12 [
	"The unwind handler should be the first temp.
	The complete flag should be the second temp.
	The state of the call and the wasMeta flag should be the last two temps, where OTMethodProxyDeactivator looks for them.
	A before hook that answers the handler itself, as one that does not return anything explicitly does, gives no state."

	<trap>
	<debuggerCompleteToSender>
	<primitive: 198>
	| deactivator complete result process state wasMeta |
	ENABLED ifFalse: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7
				  with: arg8
				  with: arg9
				  with: arg10
				  with: arg11
				  with: arg12 ].
	process := Processor activeProcess.
	process isMeta ifTrue: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7
				  with: arg8
				  with: arg9
				  with: arg10
				  with: arg11
				  with: arg12 ].
	deactivator := #slowdeactivator.
	process shiftLevelUp.
	wasMeta := true.
	state := #handler beforeExecutionWithReceiver: self arguments: {
			         arg1.
			         arg2.
			         arg3.
			         arg4.
			         arg5.
			         arg6.
			         arg7.
			         arg8.
			         arg9.
			         arg10.
			         arg11.
			         arg12 }.
	state == #handler ifTrue: [ state := nil ].
	process shiftLevelDown.
	wasMeta := false.
	result := self
		          trapMethodwith: arg1
		          with: arg2
		          with: arg3
		          with: arg4
		          with: arg5
		          with: arg6
		          with: arg7
		          with: arg8
		          with: arg9
		          with: arg10
		          with: arg11
		          with: arg12.
	process shiftLevelUp.
	wasMeta := true.
	result := #handler
		          afterExecutionWithReceiver: self
		          arguments: {
				          arg1.
				          arg2.
				          arg3.
				          arg4.
				          arg5.
				          arg6.
				          arg7.
				          arg8.
				          arg9.
				          arg10.
				          arg11.
				          arg12 }
		          returnValue: result
		          state: state.
	process shiftLevelDown.
	wasMeta := false.
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBeforeAfter class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 with: arg8 with: arg9 with: arg10 with: arg11 with: arg12 with: arg13 [
	"The unwind handler should be the first temp.
	The complete flag should be the second temp.
	The state of the call and the wasMeta flag should be the last two temps, where OTMethodProxyDeactivator looks for them.
	A before hook that answers the handler itself, as one that does not return anything explicitly does, gives no state."

	<trap>
	<debuggerCompleteToSender>
	<primitive: 198>
	| deactivator complete result process state wasMeta |
	ENABLED ifFalse: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7
				  with: arg8
				  with: arg9
				  with: arg10
				  with: arg11
				  with: arg12
				  with: arg13 ].
	process := Processor activeProcess.
	process isMeta ifTrue: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7
				  with: arg8
				  with: arg9
				  with: arg10
				  with: arg11
				  with: arg12
				  with: arg13 ].
	deactivator := #slowdeactivator.
	process shiftLevelUp.
	wasMeta := true.
	state := #handler beforeExecutionWithReceiver: self arguments: {
			         arg1.
			         arg2.
			         arg3.
			         arg4.
			         arg5.
			         arg6.
			         arg7.
			         arg8.
			         arg9.
			         arg10.
			         arg11.
			         arg12.
			         arg13 }.
	state == #handler ifTrue: [ state := nil ].
	process shiftLevelDown.
	wasMeta := false.
	result := self
		          trapMethodwith: arg1
		          with: arg2
		          with: arg3
		          with: arg4
		          with: arg5
		          with: arg6
		          with: arg7
		          with: arg8
		          with: arg9
		          with: arg10
		          with: arg11
		          with: arg12
		          with: arg13.
	process shiftLevelUp.
	wasMeta := true.
	result := #handler
		          afterExecutionWithReceiver: self
		          arguments: {
				          arg1.
				          arg2.
				          arg3.
				          arg4.
				          arg5.
				          arg6.
				          arg7.
				          arg8.
				          arg9.
				          arg10.
				          arg11.
				          arg12.
				          arg13 }
		          returnValue: result
		          state: state.
	process shiftLevelDown.
	wasMeta := false.
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBeforeAfter class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 with: arg8 with: arg9 with: arg10 with: arg11 with: arg12 with: arg13 with: arg14 [
	"The unwind handler should be the first temp.
	The complete flag should be the second temp.
	The state of the call and the wasMeta flag should be the last two temps, where OTMethodProxyDeactivator looks for them.
	A before hook that answers the handler itself, as one that does not return anything explicitly does, gives no state."

	<trap>
	<debuggerCompleteToSender>
	<primitive: 198>
	| deactivator complete result process state wasMeta |
	ENABLED ifFalse: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7
				  with: arg8
				  with: arg9
				  with: arg10
				  with: arg11
				  with: arg12
				  with: arg13
				  with: arg14 ].
	process := Processor activeProcess.
	process isMeta ifTrue: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7
				  with: arg8
				  with: arg9
				  with: arg10
				  with: arg11
				  with: arg12
				  with: arg13
				  with: arg14 ].
	deactivator := #slowdeactivator.
	process shiftLevelUp.
	wasMeta := true.
	state := #handler beforeExecutionWithReceiver: self arguments: {
			         arg1.
			         arg2.
			         arg3.
			         arg4.
			         arg5.
			         arg6.
			         arg7.
			         arg8.
			         arg9.
			         arg10.
			         arg11.
			         arg12.
			         arg13.
			         arg14 }.
	state == #handler ifTrue: [ state := nil ].
	process shiftLevelDown.
	wasMeta := false.
	result := self
		          trapMethodwith: arg1
		          with: arg2
		          with: arg3
		          with: arg4
		          with: arg5
		          with: arg6
		          with: arg7
		          with: arg8
		          with: arg9
		          with: arg10
		          with: arg11
		          with: arg12
		          with: arg13
		          with: arg14.
	process shiftLevelUp.
	wasMeta := true.
	result := #handler
		          afterExecutionWithReceiver: self
		          arguments: {
				          arg1.
				          arg2.
				          arg3.
				          arg4.
				          arg5.
				          arg6.
				          arg7.
				          arg8.
				          arg9.
				          arg10.
				          arg11.
				          arg12.
				          arg13.
				          arg14 }
		          returnValue: result
		          state: state.
	process shiftLevelDown.
	wasMeta := false.
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBeforeAfter class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 with: arg8 with: arg9 with: arg10 with: arg11 with: arg12 with: arg13 with: arg14 with: arg15 [
	"The unwind handler should be the first temp.
	The complete flag should be the second temp.
	The state of the call and the wasMeta flag should be the last two temps, where OTMethodProxyDeactivator looks for them.
	A before hook that answers the handler itself, as one that does not return anything explicitly does, gives no state."

	<trap>
	<debuggerCompleteToSender>
	<primitive: 198>
	| deactivator complete result process state wasMeta |
	ENABLED ifFalse: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7
				  with: arg8
				  with: arg9
				  with: arg10
				  with: arg11
				  with: arg12
				  with: arg13
				  with: arg14
				  with: arg15 ].
	process := Processor activeProcess.
	process isMeta ifTrue: [
			^ self
				  trapMethodwith: arg1
				  with: arg2
				  with: arg3
				  with: arg4
				  with: arg5
				  with: arg6
				  with: arg7
				  with: arg8
				  with: arg9
				  with: arg10
				  with: arg11
				  with: arg12
				  with: arg13
				  with: arg14
				  with: arg15 ].
	deactivator := #slowdeactivator.
	process shiftLevelUp.
	wasMeta := true.
	state := #handler beforeExecutionWithReceiver: self arguments: {
			         arg1.
			         arg2.
			         arg3.
			         arg4.
			         arg5.
			         arg6.
			         arg7.
			         arg8.
			         arg9.
			         arg10.
			         arg11.
			         arg12.
			         arg13.
			         arg14.
			         arg15 }.
	state == #handler ifTrue: [ state := nil ].
	process shiftLevelDown.
	wasMeta := false.
	result := self
		          trapMethodwith: arg1
		          with: arg2
		          with: arg3
		          with: arg4
		          with: arg5
		          with: arg6
		          with: arg7
		          with: arg8
		          with: arg9
		          with: arg10
		          with: arg11
		          with: arg12
		          with: arg13
		          with: arg14
		          with: arg15.
	process shiftLevelUp.
	wasMeta := true.
	result := #handler
		          afterExecutionWithReceiver: self
		          arguments: {
				          arg1.
				          arg2.
				          arg3.
				          arg4.
				          arg5.
				          arg6.
				          arg7.
				          arg8.
				          arg9.
				          arg10.
				          arg11.
				          arg12.
				          arg13.
				          arg14.
				          arg15 }
		          returnValue: result
		          state: state.
	process shiftLevelDown.
	wasMeta := false.
	complete := true.
	^ result
]
