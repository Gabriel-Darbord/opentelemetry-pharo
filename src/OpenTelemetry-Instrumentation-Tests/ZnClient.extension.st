Extension { #name : 'ZnClient' }

{ #category : '*OpenTelemetry-Instrumentation-Tests' }
ZnClient >> otSocketStreamTimeout [
	"The socket stream timeout this client was given. Zinc keeps it as the socketStreamTimeout option where it has one, which timeout: writes there, while Pharo 15's timeout still reads the option it replaced. Pharo 9's Zinc has no options object, and keeps it as the client's own timeout option."

	| optionsClass |
	optionsClass := self class environment at: #ZnOptions ifAbsent: [ ^ self optionAt: #timeout ifAbsent: [ nil ] ].
	^ (optionsClass globalDefault includesKey: #socketStreamTimeout)
		  ifTrue: [ self localOptions at: #socketStreamTimeout ]
		  ifFalse: [ self timeout ]
]
