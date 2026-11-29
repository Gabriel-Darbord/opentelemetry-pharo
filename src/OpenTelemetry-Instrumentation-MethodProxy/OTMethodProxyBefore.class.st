"
I am the specialized MethodProxy trap used when an instrumentation only needs a before hook.

I run the handler before the original method while preserving the unwind behavior expected by MethodProxy.
"
Class {
	#name : 'OTMethodProxyBefore',
	#superclass : 'OTMethodProxy',
	#category : 'OpenTelemetry-Instrumentation-MethodProxy',
	#package : 'OpenTelemetry-Instrumentation-MethodProxy'
}

{ #category : 'evaluating' }
OTMethodProxyBefore class >> prototypeTrap [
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
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBefore class >> trapMethod [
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
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBefore class >> trapMethodwith: arg1 [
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
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBefore class >> trapMethodwith: arg1 with: arg2 [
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
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBefore class >> trapMethodwith: arg1 with: arg2 with: arg3 [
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
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBefore class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 [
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
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBefore class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 [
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
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBefore class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 [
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
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBefore class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 [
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
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBefore class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 with: arg8 [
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
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBefore class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 with: arg8 with: arg9 [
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
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBefore class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 with: arg8 with: arg9 with: arg10 [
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
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBefore class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 with: arg8 with: arg9 with: arg10 with: arg11 [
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
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBefore class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 with: arg8 with: arg9 with: arg10 with: arg11 with: arg12 [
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
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBefore class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 with: arg8 with: arg9 with: arg10 with: arg11 with: arg12 with: arg13 [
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
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBefore class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 with: arg8 with: arg9 with: arg10 with: arg11 with: arg12 with: arg13 with: arg14 [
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
	complete := true.
	^ result
]

{ #category : 'generated traps' }
OTMethodProxyBefore class >> trapMethodwith: arg1 with: arg2 with: arg3 with: arg4 with: arg5 with: arg6 with: arg7 with: arg8 with: arg9 with: arg10 with: arg11 with: arg12 with: arg13 with: arg14 with: arg15 [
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
	complete := true.
	^ result
]
