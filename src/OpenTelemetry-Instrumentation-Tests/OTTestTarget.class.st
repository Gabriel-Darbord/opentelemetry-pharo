Class {
	#name : 'OTTestTarget',
	#superclass : 'Object',
	#category : 'OpenTelemetry-Instrumentation-Tests',
	#package : 'OpenTelemetry-Instrumentation-Tests'
}

{ #category : 'as yet unclassified' }
OTTestTarget >> add: anInteger to: anotherInteger [
	"A method of two arguments, which fails when anInteger is nil."

	^ anInteger + anotherInteger
]

{ #category : 'as yet unclassified' }
OTTestTarget >> answer [

	^ 42
]

{ #category : 'as yet unclassified' }
OTTestTarget >> answerAfterNotifying [
	"Signal two notifications, which nothing handles, so both resume, then answer."

	Notification signal: 'first'.
	Notification signal: 'second'.
	^ 42
]

{ #category : 'as yet unclassified' }
OTTestTarget >> answerResumedWarning [
	"Answer one more than what resumes a warning."

	^ (Warning signal: 'resume me') + 1
]

{ #category : 'as yet unclassified' }
OTTestTarget >> fail [

	Error signal
]

{ #category : 'as yet unclassified' }
OTTestTarget >> failAfterNotifying [
	"Signal a notification, which nothing handles, so it resumes, then fail."

	Notification signal: 'resumed'.
	^ Error signal: 'cut short'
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

{ #category : 'as yet unclassified' }
OTTestTarget >> valueOf: aBlock [

	^ aBlock value
]
