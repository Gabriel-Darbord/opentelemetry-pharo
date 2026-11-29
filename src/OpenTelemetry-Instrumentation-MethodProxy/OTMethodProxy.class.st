"
I am the superclass of the proxies of OpenTelemetry, each of which runs only the hooks that its instrumentation implements.

I install a trap as MpMethodProxy does, but with the deactivator of my subclass, which runs the hooks of the instrumentation when a call is cut short. That deactivator relies on the layout of the traps of my subclass, which OpenTelemetry owns, rather than on the layout of the traps of MethodProxies.
"
Class {
	#name : 'OTMethodProxy',
	#superclass : 'MpMethodProxy',
	#category : 'OpenTelemetry-Instrumentation-MethodProxy',
	#package : 'OpenTelemetry-Instrumentation-MethodProxy'
}

{ #category : 'accessing' }
OTMethodProxy class >> deactivatorClass [
	"Answer the class of the deactivator of my traps, which runs the hooks of the instrumentation when a call is cut short."

	^ OTMethodProxyDeactivator
]

{ #category : 'testing' }
OTMethodProxy class >> isAbstract [

	^ self == OTMethodProxy
]

{ #category : 'installation' }
OTMethodProxy >> install [
	"Install my trap as MpMethodProxy>>#install does, with the deactivator of my class from the start."

	| slowdeactivator newTrap index trapSelector |
	self disableInstrumentation.

	thisProcess runInMetaLevel: [
			(proxifiedMethod hasPragmaNamed: #noInstrumentation) ifTrue: [ ^ MpCannotInstall signalWith: self ].

			slowdeactivator := self class deactivatorClass withHandler: handler.

			newTrap := self prototypeTrapMethod copy.
			trapSelector := newTrap selector.
			newTrap selector: proxifiedMethod selector.
			newTrap methodClass: proxifiedMethod methodClass.

			hiddenSelector := MpHiddenSelector new
				                  proxifiedSelector: proxifiedMethod selector;
				                  yourself.

			index := newTrap literals indexOf: trapSelector.
			newTrap literalAt: index put: hiddenSelector.

			index := newTrap literals indexOf: #handler.
			index > 0 ifTrue: [ newTrap literalAt: index put: handler ].

			index := newTrap literals indexOf: #slowdeactivator.
			newTrap literalAt: index put: slowdeactivator.

			wrappedMethod := proxifiedMethod methodClass methodDict at: proxifiedMethod selector.

			proxifiedMethod methodClass methodDict at: hiddenSelector put: proxifiedMethod.
			proxifiedMethod methodClass methodDict at: proxifiedMethod selector put: newTrap.

			trapMethod := newTrap ]
]
