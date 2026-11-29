"
I stand in for a method in its method dictionary until it first runs, as code coverage tools do: the virtual machine sends me #run:with:in: instead of running a method, and I put the method back and run it.

I am used to verify that an instrumented call still unwinds through a deactivator whose method is such an object.
"
Class {
	#name : 'OTObjectAsMethodTestWrapper',
	#superclass : 'ProtoObject',
	#instVars : [
		'methodClass',
		'selector',
		'original',
		'hasRun'
	],
	#category : 'OpenTelemetry-Instrumentation-MethodProxy-Tests',
	#package : 'OpenTelemetry-Instrumentation-MethodProxy-Tests'
}

{ #category : 'instance creation' }
OTObjectAsMethodTestWrapper class >> on: aClass selector: aSelector [

	^ self basicNew setClass: aClass selector: aSelector
]

{ #category : 'reflective operations' }
OTObjectAsMethodTestWrapper >> doesNotUnderstand: aMessage [
	"Answer for the method I stand in for, as the tools that read a method dictionary expect one."

	^ original perform: aMessage selector withArguments: aMessage arguments
]

{ #category : 'accessing' }
OTObjectAsMethodTestWrapper >> hasRun [

	^ hasRun
]

{ #category : 'installing' }
OTObjectAsMethodTestWrapper >> install [

	methodClass methodDictionary at: selector put: self
]

{ #category : 'evaluating' }
OTObjectAsMethodTestWrapper >> run: aSelector with: arguments in: aReceiver [
	"Put the method back, then run it through a send, whatever stood in my place."

	hasRun := true.
	self uninstall.
	^ aReceiver perform: aSelector withArguments: arguments
]

{ #category : 'initialization' }
OTObjectAsMethodTestWrapper >> setClass: aClass selector: aSelector [

	methodClass := aClass.
	selector := aSelector.
	original := aClass methodDictionary at: aSelector.
	hasRun := false
]

{ #category : 'installing' }
OTObjectAsMethodTestWrapper >> uninstall [

	methodClass methodDictionary at: selector put: original
]
