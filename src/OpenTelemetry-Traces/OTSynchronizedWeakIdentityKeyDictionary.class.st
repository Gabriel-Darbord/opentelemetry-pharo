"
I am a weak identity-keyed dictionary that processes can share: #at:ifAbsent:, #at:put: and #removeKeyNow:ifAbsent: each run under my mutex, and #critical: runs any other use under it.

OTSpan keeps the current context of each process in me, keyed by the process. A process of higher priority can preempt another in the middle of a lookup, an insertion, a removal or a rehash, which would lose entries, keep duplicates or answer another entry.

The image's finalization removes my entries too, and it must never wait for a process that holds me, which may be stopped in a debugger or preempted by busy processes: from Pharo 15 all of the image's finalization waits for it. From Pharo 11, where weak keys are ephemerons, it sends me #removeKey:ifAbsent: for each collected key. In Pharo 10 it would leave the entries of collected keys in place, so I register for its older scheme, which sends me #finalizeValues. Both take my mutex only when it is free, and otherwise leave their work to the process that holds me, which does it before letting go of me. So #removeKey:ifAbsent: may answer before the entry is gone, and a process that must see an entry gone sends #removeKeyNow:ifAbsent:.

My mutex is reentrant: a method that runs under it can call another one.
"
Class {
	#name : 'OTSynchronizedWeakIdentityKeyDictionary',
	#superclass : 'WeakIdentityKeyDictionary',
	#instVars : [
		'mutex',
		'deferredRemovals',
		'finalizationDeferred'
	],
	#category : 'OpenTelemetry-Traces',
	#package : 'OpenTelemetry-Traces'
}

{ #category : 'instance creation' }
OTSynchronizedWeakIdentityKeyDictionary class >> new [
	"Dictionary>>#rehash fills an instance made with #new: only to take its array, so that one does not register for finalization."

	^ super new
		  registerForFinalization;
		  yourself
]

{ #category : 'accessing' }
OTSynchronizedWeakIdentityKeyDictionary >> at: key ifAbsent: aBlock [

	| found value |
	found := true.
	value := self critical: [ super at: key ifAbsent: [ found := false ] ].
	^ found
		  ifTrue: [ value ]
		  ifFalse: [ aBlock value ]
]

{ #category : 'accessing' }
OTSynchronizedWeakIdentityKeyDictionary >> at: key put: anObject [

	^ self critical: [ super at: key put: anObject ]
]

{ #category : 'copying' }
OTSynchronizedWeakIdentityKeyDictionary >> copy [
	"Copy me while no other process changes me."

	^ self critical: [ super copy ]
]

{ #category : 'synchronization' }
OTSynchronizedWeakIdentityKeyDictionary >> critical: aBlock [
	"Evaluate aBlock while no other process uses me, then do what finalization left me meanwhile."

	^ mutex critical: [
			  | answer |
			  answer := aBlock value.
			  self finishDeferredFinalization.
			  answer ]
]

{ #category : 'finalization' }
OTSynchronizedWeakIdentityKeyDictionary >> finalizeValues [
	"Pharo 10's finalization sends me this, since I registered for it, to drop the entries whose key was collected. It must never wait: while another process holds me, that process drops them before letting go of me."

	mutex tryEnterCritical: [ super finalizeValues ] ifLocked: [ finalizationDeferred := true ]
]

{ #category : 'finalization' }
OTSynchronizedWeakIdentityKeyDictionary >> finishDeferredFinalization [
	"Do what finalization left me while another process held me. I run under my mutex."

	deferredRemovals flush: [ :key | super removeKey: key ifAbsent: [ ] ].
	finalizationDeferred ifTrue: [
			finalizationDeferred := false.
			super finalizeValues ]
]

{ #category : 'initialization' }
OTSynchronizedWeakIdentityKeyDictionary >> initialize: anInteger [

	self initializeSynchronization.
	super initialize: anInteger
]

{ #category : 'initialization' }
OTSynchronizedWeakIdentityKeyDictionary >> initializeSynchronization [

	mutex := Mutex new.
	deferredRemovals := WaitfreeQueue new.
	finalizationDeferred := false
]

{ #category : 'copying' }
OTSynchronizedWeakIdentityKeyDictionary >> postCopy [

	super postCopy.
	self
		initializeSynchronization;
		registerForFinalization
]

{ #category : 'finalization' }
OTSynchronizedWeakIdentityKeyDictionary >> registerForFinalization [
	"Where weak keys are not ephemerons (Pharo 10), the image drops the entries whose key was collected only from the dictionaries registered for its older finalization scheme, which sends them #finalizeValues."

	(WeakArray respondsTo: #addWeakDependent:) ifTrue: [ WeakArray addWeakDependent: self ]
]

{ #category : 'private' }
OTSynchronizedWeakIdentityKeyDictionary >> rehash [
	"Count my entries again once rehashed. In Pharo 10, where weak keys are not ephemerons, Dictionary>>#rehash leaves out the entries whose key was collected before finalization dropped them, but keeps counting them."

	super rehash.
	tally := array count: [ :each | each notNil ]
]

{ #category : 'removing' }
OTSynchronizedWeakIdentityKeyDictionary >> removeKey: key ifAbsent: aBlock [
	"From Pharo 11, the image's finalization sends me this to remove the entry of a key that was collected. It must never wait: while another process holds me, I answer nil at once, and that process removes the entry before letting go of me."

	^ mutex tryEnterCritical: [ super removeKey: key ifAbsent: aBlock ] ifLocked: [
			  deferredRemovals nextPut: key.
			  nil ]
]

{ #category : 'removing' }
OTSynchronizedWeakIdentityKeyDictionary >> removeKeyNow: key ifAbsent: aBlock [
	"Remove key before answering, waiting for any other process that holds me. Answer the value it had, or the value of aBlock if it had none."

	| found value |
	found := true.
	value := self critical: [ super removeKey: key ifAbsent: [ found := false ] ].
	^ found
		  ifTrue: [ value ]
		  ifFalse: [ aBlock value ]
]
