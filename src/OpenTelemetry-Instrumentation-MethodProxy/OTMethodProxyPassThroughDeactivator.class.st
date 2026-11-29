"
I am the slow-path unwind handler used by OTMethodProxyPassThrough.

When an instrumented execution is cut short, by an exception, a non-local return or the termination of its process, I locate the trap context, run the abnormal-exit hook, and mark the trap as complete. A pass-through trap runs no hook of its own, so it has no wasMeta flag and keeps no state of the call.
"
Class {
	#name : 'OTMethodProxyPassThroughDeactivator',
	#superclass : 'OTMethodProxyDeactivator',
	#category : 'OpenTelemetry-Instrumentation-MethodProxy',
	#package : 'OpenTelemetry-Instrumentation-MethodProxy'
}

{ #category : 'evaluating' }
OTMethodProxyPassThroughDeactivator >> value [
	"Execution handler for the slow path. An exception, a non-local return or the termination of the process cut the call short.
	Do as OTMethodProxyDeactivator>>#value does, for a trap that runs no hook of its own."

	| trapContext |
	thisProcess shiftLevelUp.
	trapContext := self trapContext.
	handler aboutToReturnWithReceiver: trapContext receiver arguments: trapContext arguments state: nil.
	thisProcess shiftLevelDown.

	"Mark execution as complete to avoid double execution of the handler."
	trapContext tempAt: (self completeIndexIn: trapContext method) put: true
]
