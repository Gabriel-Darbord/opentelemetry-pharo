"
I check how MethodProxy-backed instrumentations hand the state of each call from the before hook to the after and abnormal-exit hooks, how each way out of a call runs them, and the layout of the traps that keep that state.
"
Class {
	#name : 'OTMethodProxyCallStateTest',
	#superclass : 'TestCase',
	#instVars : [
		'target'
	],
	#category : 'OpenTelemetry-Instrumentation-MethodProxy-Tests',
	#package : 'OpenTelemetry-Instrumentation-MethodProxy-Tests'
}

{ #category : 'asserting' }
OTMethodProxyCallStateTest >> assertAfterHookGotTheStateOf: anInstrumentationClass [

	| calls |
	calls := anInstrumentationClass calls.
	self assert: (self hooksRunBy: anInstrumentationClass) equals: #( #before #after ).
	self assert: calls first third isNotNil.
	self assert: calls last fourth identicalTo: calls first third.
	self deny: Processor activeProcess isMeta
]

{ #category : 'private' }
OTMethodProxyCallStateTest >> hooksRunBy: anInstrumentationClass [
	"Answer the names of the hooks that ran, in order."

	^ anInstrumentationClass calls collect: [ :each | each first ] as: Array
]

{ #category : 'private' }
OTMethodProxyCallStateTest >> indexOf: aName in: aTrap [
	"Answer the index of the temporary named aName in the context of aTrap, arguments included."

	^ (aTrap ast scope lookupVar: aName) index
]

{ #category : 'private' }
OTMethodProxyCallStateTest >> returnThrough: aTarget [
	"Return from here through the instrumented method, from the block that it evaluates."

	aTarget valueOf: [ ^ #returned ].
	^ #notReached
]

{ #category : 'running' }
OTMethodProxyCallStateTest >> setUp [

	super setUp.
	target := OTTestTarget new
]

{ #category : 'tests' }
OTMethodProxyCallStateTest >> testAfterHookRunsWithTheStateOnNonLocalReturn [

	self withInstrumentation: OTMethodProxyStateTestInstrumentation do: [
			self assert: (self returnThrough: target) equals: #returned.
			self assertAfterHookGotTheStateOf: OTMethodProxyStateTestInstrumentation ]
]

{ #category : 'tests' }
OTMethodProxyCallStateTest >> testAfterHookRunsWithTheStateWhenTheMethodFails [
	"Without an abnormal-exit hook, a call cut short by an exception runs the after hook with a nil return value and the state of the call."

	self withInstrumentation: OTMethodProxyStateTestInstrumentation do: [
			self should: [ target add: nil to: 4 ] raise: Error.
			self assertAfterHookGotTheStateOf: OTMethodProxyStateTestInstrumentation.
			self assert: OTMethodProxyStateTestInstrumentation calls last third isNil ]
]

{ #category : 'tests' }
OTMethodProxyCallStateTest >> testAfterHookRunsWithTheStateWhenTheProcessTerminates [

	| process |
	self withInstrumentation: OTMethodProxyStateTestInstrumentation do: [
			process := [ target spanAfterWaitingOn: Semaphore new ] forkAt: Processor activePriority + 1.
			"The process now waits inside the instrumented method."
			process terminate.
			self assert: process isTerminated.
			self assertAfterHookGotTheStateOf: OTMethodProxyStateTestInstrumentation ]
]

{ #category : 'tests' }
OTMethodProxyCallStateTest >> testAfterHookWithStateOnly [
	"An instrumentation that implements only the after hook that receives the state of the call runs it, also when a call is cut short."

	self assert: OTMethodProxyAfterStateTestInstrumentation hasAfterHook.
	self assert: OTMethodProxyAfterStateTestInstrumentation methodProxyClass identicalTo: OTMethodProxyAfter.
	self withInstrumentation: OTMethodProxyAfterStateTestInstrumentation do: [
			self assert: (target add: 3 to: 4) equals: 7.
			self should: [ target add: nil to: 4 ] raise: Error.
			self assert: OTMethodProxyAfterStateTestInstrumentation calls asArray equals: {
					{
						#after.
						#( 3 4 ).
						7.
						nil }.
					{
						#after.
						#( nil 4 ).
						nil.
						nil } }.
			self deny: Processor activeProcess isMeta ]
]

{ #category : 'tests' }
OTMethodProxyCallStateTest >> testBeforeHookAnsweringItselfGivesNoState [
	"A before hook that does not return anything explicitly answers the instrumentation, which does not become the state of the call."

	self withInstrumentation: OTMethodProxyForgetfulTestInstrumentation do: [
			self assert: target answer equals: 42.
			self assert: OTMethodProxyForgetfulTestInstrumentation calls asArray equals: {
					{
						#before.
						#(  ) }.
					{
						#after.
						#(  ).
						42.
						nil } } ]
]

{ #category : 'tests' }
OTMethodProxyCallStateTest >> testEachTrapHasTheDeactivatorOfItsProxy [
	"The trap that installs each kind of proxy runs the deactivator of that proxy from the start."

	{
		OTMethodProxyStateTestInstrumentation.
		OTMethodProxyAfterStateTestInstrumentation.
		OTMethodProxyBeforeOnlyTestInstrumentation.
		OTMethodProxyAbortedOnlyTestInstrumentation } do: [ :instrumentation |
			self withInstrumentation: instrumentation do: [
					| deactivators |
					deactivators := (OTTestTarget >> #answer) literals select: [ :each | each isKindOf: MpDeactivator ].
					self assert: deactivators size equals: 1.
					self assert: (deactivators first isMemberOf: instrumentation methodProxyClass deactivatorClass) ] ]
]

{ #category : 'tests' }
OTMethodProxyCallStateTest >> testOldUnwindHookStillRuns [
	"An instrumentation that overrides aboutToReturnWithReceiver:arguments:, the unwind hook of MethodProxies, still runs it, whatever the trap."

	{
		OTMethodProxyBefore.
		OTMethodProxyAfter.
		OTMethodProxyBeforeAfter } do: [ :proxyClass |
			OTMethodProxyUnwindTestInstrumentation proxyClass: proxyClass.
			[
				self withInstrumentation: OTMethodProxyUnwindTestInstrumentation do: [
						self should: [ target add: nil to: 4 ] raise: Error.
						self assert: OTMethodProxyUnwindTestInstrumentation calls last equals: {
								#aboutToReturn.
								#( nil 4 ) }.
						self deny: ((self hooksRunBy: OTMethodProxyUnwindTestInstrumentation) includes: #after).
						self deny: Processor activeProcess isMeta ] ] ensure: [ OTMethodProxyUnwindTestInstrumentation proxyClass: nil ] ]
]

{ #category : 'tests' }
OTMethodProxyCallStateTest >> testOnlyTheAfterHookGetsTheStateWhenItRaises [
	"When the after hook raises, the abnormal-exit hook still runs, without the state of the call, which the after hook already received: what the state holds is cleaned up once."

	| calls |
	self withInstrumentation: OTMethodProxyFailingAfterTestInstrumentation do: [
			self should: [ target answer ] raise: Error.
			calls := OTMethodProxyFailingAfterTestInstrumentation calls.
			self assert: (self hooksRunBy: OTMethodProxyFailingAfterTestInstrumentation) equals: #( #before #after #aborted ).
			self assert: calls second fourth identicalTo: calls first third.
			self assert: calls third third isNil.
			self deny: Processor activeProcess isMeta ]
]

{ #category : 'tests' }
OTMethodProxyCallStateTest >> testStateReachesTheAfterHookOfAMethodWithArguments [

	| calls |
	self withInstrumentation: OTMethodProxyStateTestInstrumentation do: [
			self assert: (target add: 3 to: 4) equals: 7.
			self assertAfterHookGotTheStateOf: OTMethodProxyStateTestInstrumentation.
			calls := OTMethodProxyStateTestInstrumentation calls.
			self assert: calls first second equals: #( 3 4 ).
			self assert: calls last second equals: #( 3 4 ).
			self assert: calls last third equals: 7 ]
]

{ #category : 'tests' }
OTMethodProxyCallStateTest >> testTerminatingACallRunsTheAbortedHookWhileAnObjectStandsInForTheDeactivator [
	"Until a method first runs, a code coverage tool or a MetaLink may keep in its place an object that runs it when sent the message. Unwinding a call still runs the deactivator then."

	| wrapper process |
	wrapper := OTObjectAsMethodTestWrapper on: OTMethodProxyPassThroughDeactivator selector: #value.
	self withInstrumentation: OTMethodProxyAbortedOnlyTestInstrumentation do: [
			wrapper install.
			[
				process := [ target spanAfterWaitingOn: Semaphore new ] forkAt: Processor activePriority + 1.
				"The process now waits inside the instrumented method."
				process terminate ] ensure: [ wrapper uninstall ].
			self assert: process isTerminated.
			self assert: wrapper hasRun.
			self assert: OTMethodProxyAbortedOnlyTestInstrumentation didAbort ]
]

{ #category : 'tests' }
OTMethodProxyCallStateTest >> testTerminatingAPassThroughCallRunsTheAbortedHook [

	| process |
	self withInstrumentation: OTMethodProxyAbortedOnlyTestInstrumentation do: [
			process := [ target spanAfterWaitingOn: Semaphore new ] forkAt: Processor activePriority + 1.
			"The process now waits inside the instrumented method."
			process terminate.
			self assert: process isTerminated.
			self assert: OTMethodProxyAbortedOnlyTestInstrumentation didAbort ]
]

{ #category : 'tests' }
OTMethodProxyCallStateTest >> testTrapsKeepTheirFlagsWhereTheirDeactivatorLooks [
	"Every trap of every proxy, for 0 to 15 arguments, keeps the unwind handler first, then the complete flag, the wasMeta flag and the state of the call where the deactivator of that proxy looks for them."

	OTMethodProxy allSubclasses do: [ :proxyClass |
			| deactivator |
			deactivator := proxyClass deactivatorClass new.
			0 to: 15 do: [ :numArgs |
					| trap |
					trap := proxyClass class methods detect: [ :each | each numArgs = numArgs and: [ each selector beginsWith: 'trapMethod' ] ].
					self assert: (trap hasPragmaNamed: #trap).
					self assert: (self indexOf: 'deactivator' in: trap) equals: numArgs + 1.
					self assert: (self indexOf: 'complete' in: trap) equals: (deactivator completeIndexIn: trap).
					(deactivator isKindOf: OTMethodProxyPassThroughDeactivator) ifFalse: [
							self assert: (self indexOf: 'state' in: trap) equals: (deactivator stateIndexIn: trap).
							self assert: (self indexOf: 'wasMeta' in: trap) equals: (deactivator wasMetaIndexIn: trap) ] ] ]
]

{ #category : 'private' }
OTMethodProxyCallStateTest >> withInstrumentation: anInstrumentationClass do: aBlock [

	anInstrumentationClass install.
	^ [ aBlock value ] ensure: [ anInstrumentationClass uninstall ]
]
