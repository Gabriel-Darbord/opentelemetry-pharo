"
I am a weak identity-keyed dictionary that processes can share: #at:ifAbsent:, #at:put: and #removeKey:ifAbsent: each run under my mutex, and #critical: runs any other use under it.

OTSpan keeps the current context of each process in me, keyed by the process. Many processes use me at once, and a process of higher priority can preempt another in the middle of a lookup, an insertion, a removal or a rehash, which would lose entries, keep duplicates or answer another entry. From Pharo 11, where weak keys are ephemerons, the Finalization Process removes the entry of a collected process by sending me #removeKey:ifAbsent:, at its own priority, so that removal takes the mutex as well.

My mutex is reentrant: a method that runs under it can call another one.
"
Class {
	#name : 'OTSynchronizedWeakIdentityKeyDictionary',
	#superclass : 'WeakIdentityKeyDictionary',
	#instVars : [
		'mutex'
	],
	#category : 'OpenTelemetry-Traces',
	#package : 'OpenTelemetry-Traces'
}

{ #category : 'accessing' }
OTSynchronizedWeakIdentityKeyDictionary >> at: key ifAbsent: aBlock [

	| found value |
	found := true.
	value := mutex critical: [ super at: key ifAbsent: [ found := false ] ].
	^ found
		  ifTrue: [ value ]
		  ifFalse: [ aBlock value ]
]

{ #category : 'accessing' }
OTSynchronizedWeakIdentityKeyDictionary >> at: key put: anObject [

	^ mutex critical: [ super at: key put: anObject ]
]

{ #category : 'synchronization' }
OTSynchronizedWeakIdentityKeyDictionary >> critical: aBlock [
	"Evaluate aBlock while no other process uses me."

	^ mutex critical: aBlock
]

{ #category : 'initialization' }
OTSynchronizedWeakIdentityKeyDictionary >> initialize: anInteger [

	mutex := Mutex new.
	super initialize: anInteger
]

{ #category : 'copying' }
OTSynchronizedWeakIdentityKeyDictionary >> postCopy [

	mutex := Mutex new.
	super postCopy
]

{ #category : 'private' }
OTSynchronizedWeakIdentityKeyDictionary >> rehash [
	"Count my entries again once rehashed. In Pharo 10, where weak keys are not ephemerons yet, Dictionary>>#rehash keeps the old tally while it leaves out the entries whose key was collected, so the tally would keep counting them and I would grow without end as processes come and go."

	mutex critical: [
		super rehash.
		tally := array count: [ :each | each notNil ] ]
]

{ #category : 'removing' }
OTSynchronizedWeakIdentityKeyDictionary >> removeKey: key ifAbsent: aBlock [
	"The Finalization Process also sends me this, to remove the entry of a key that was collected."

	| found value |
	found := true.
	value := mutex critical: [ super removeKey: key ifAbsent: [ found := false ] ].
	^ found
		  ifTrue: [ value ]
		  ifFalse: [ aBlock value ]
]
