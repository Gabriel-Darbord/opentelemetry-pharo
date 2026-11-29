Class {
	#name : 'OTTestTarget',
	#superclass : 'Object',
	#category : 'OpenTelemetry-Instrumentation-Tests',
	#package : 'OpenTelemetry-Instrumentation-Tests'
}

{ #category : 'as yet unclassified' }
OTTestTarget >> answer [

	^ 42
]

{ #category : 'as yet unclassified' }
OTTestTarget >> fail [

	Error signal
]

{ #category : 'as yet unclassified' }
OTTestTarget >> failAfterRecursing: anInteger [
	"Call myself anInteger times, then signal an error from the innermost call, which unwinds every call."

	anInteger = 0 ifTrue: [ ^ Error signal: 'innermost' ].
	^ self failAfterRecursing: anInteger - 1
]

{ #category : 'as yet unclassified' }
OTTestTarget >> handledFail [

	[ self error ]
		on: Error
		do: [ :e |  ]
]

{ #category : 'as yet unclassified' }
OTTestTarget >> indirectAnswer [

	^ self answer
]

{ #category : 'as yet unclassified' }
OTTestTarget >> recurse: anInteger [
	"Call myself anInteger times. Answer, innermost call first, what each call saw: the span current when it started, the span current once the inner call returned, and whether that span had ended by then."

	| after before inner |
	before := OTSpan current.
	inner := anInteger = 0
		         ifTrue: [ #(  ) ]
		         ifFalse: [ self recurse: anInteger - 1 ].
	after := OTSpan current.
	^ inner copyWith: {
			  before.
			  after.
			  after hasEnded }
]

{ #category : 'as yet unclassified' }
OTTestTarget >> spanAfterWaitingOn: aSemaphore [
	"Wait on aSemaphore, so that another process can run this method meanwhile, then answer the span that is current here."

	aSemaphore wait.
	^ OTSpan current
]

{ #category : 'as yet unclassified' }
OTTestTarget >> suppressedAnswer [

	^ self answer
]
