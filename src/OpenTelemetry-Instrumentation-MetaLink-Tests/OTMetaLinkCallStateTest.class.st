"
I check how MetaLink-backed instrumentations hand the state of each call from the enter hook to the exit and exception hooks, and when those hooks run.
"
Class {
	#name : 'OTMetaLinkCallStateTest',
	#superclass : 'TestCase',
	#instVars : [
		'target'
	],
	#category : 'OpenTelemetry-Instrumentation-MetaLink-Tests',
	#package : 'OpenTelemetry-Instrumentation-MetaLink-Tests'
}

{ #category : 'private' }
OTMetaLinkCallStateTest >> hooksRun [
	"Answer the names of the hooks that ran, in order."

	^ OTStateMetaLinkTestInstrumentation calls collect: [ :each | each first ] as: Array
]

{ #category : 'private' }
OTMetaLinkCallStateTest >> returnThrough: aTarget [
	"Return from here through the instrumented method, from the block that it evaluates."

	aTarget valueOf: [ ^ #returned ].
	^ #notReached
]

{ #category : 'running' }
OTMetaLinkCallStateTest >> setUp [

	super setUp.
	target := OTTestTarget new
]

{ #category : 'tests' }
OTMetaLinkCallStateTest >> testEnterHookAnsweringItselfGivesNoState [
	"An enter hook that does not return anything explicitly answers the instrumentation, which does not become the state of the call."

	self withInstrumentation: OTForgetfulMetaLinkTestInstrumentation do: [
			self assert: target answer equals: 42.
			self assert: OTForgetfulMetaLinkTestInstrumentation calls asArray equals: {
					{ #enter }.
					{ #exit. 42. nil } } ]
]

{ #category : 'tests' }
OTMetaLinkCallStateTest >> testExceptionHookRunsOnceWithTheExceptionThatCutsTheCallShort [

	| calls error |
	self withInstrumentation: OTStateMetaLinkTestInstrumentation do: [
			[ target failAfterNotifying ]
				on: Error
				do: [ :e | error := e ].
			calls := OTStateMetaLinkTestInstrumentation calls.
			self assert: self hooksRun equals: #( #enter #exception #exit ).
			self assert: calls second second identicalTo: error.
			self assert: calls second third identicalTo: calls first second.
			self assert: calls third third identicalTo: calls first second ]
]

{ #category : 'tests' }
OTMetaLinkCallStateTest >> testExitHookWithStateOnly [
	"An instrumentation that implements only the exit hook that receives the state of the call runs it."

	| calls |
	self assert: OTStateMetaLinkTestInstrumentation hasMethodExitHook.
	self assert: OTStateMetaLinkTestInstrumentation hasMethodExceptionHook.
	self assert: OTStateMetaLinkTestInstrumentation metalinkSelector equals: #runWithEnterExitAndExceptionHandling:.
	self withInstrumentation: OTStateMetaLinkTestInstrumentation do: [
			self assert: (target add: 3 to: 4) equals: 7.
			calls := OTStateMetaLinkTestInstrumentation calls.
			self assert: self hooksRun equals: #( #enter #exit ).
			self assert: calls last second equals: 7.
			self assert: calls last third identicalTo: calls first second ]
]

{ #category : 'tests' }
OTMetaLinkCallStateTest >> testNonLocalReturnRunsTheExitHookOnly [

	| calls |
	self withInstrumentation: OTStateMetaLinkTestInstrumentation do: [
			self assert: (self returnThrough: target) equals: #returned.
			calls := OTStateMetaLinkTestInstrumentation calls.
			self assert: self hooksRun equals: #( #enter #exit ).
			self assert: calls last third identicalTo: calls first second ]
]

{ #category : 'tests' }
OTMetaLinkCallStateTest >> testResumedExceptionsDoNotRunTheExceptionHook [
	"Notifications that nothing handles resume, so the call is not cut short."

	self withInstrumentation: OTStateMetaLinkTestInstrumentation do: [
			self assert: target answerAfterNotifying equals: 42.
			self assert: self hooksRun equals: #( #enter #exit ) ]
]

{ #category : 'tests' }
OTMetaLinkCallStateTest >> testResumptionValueReachesTheSignaller [

	self withInstrumentation: OTStateMetaLinkTestInstrumentation do: [
			self
				assert: ([ target answerResumedWarning ]
						 on: Warning
						 do: [ :warning | warning resume: 41 ])
				equals: 42.
			self
				assert: ([
						 [ target answerResumedWarning ]
							 on: Warning
							 do: [ :warning | warning pass ] ]
						 on: Warning
						 do: [ :warning | warning resume: 41 ])
				equals: 42.
			self assert: self hooksRun equals: #( #enter #exit #enter #exit ) ]
]

{ #category : 'tests' }
OTMetaLinkCallStateTest >> testTerminationRunsTheExitHookOnly [

	| calls process |
	self withInstrumentation: OTStateMetaLinkTestInstrumentation do: [
			process := [ target spanAfterWaitingOn: Semaphore new ] forkAt: Processor activePriority + 1.
			"The process now waits inside the instrumented method."
			process terminate.
			self assert: process isTerminated.
			calls := OTStateMetaLinkTestInstrumentation calls.
			self assert: self hooksRun equals: #( #enter #exit ).
			self assert: calls last third identicalTo: calls first second ]
]

{ #category : 'private' }
OTMetaLinkCallStateTest >> withInstrumentation: anInstrumentationClass do: aBlock [

	anInstrumentationClass install.
	^ [ aBlock value ] ensure: [ anInstrumentationClass uninstall ]
]
