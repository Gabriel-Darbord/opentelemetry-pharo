# Instrumentation API

This guide is about writing Pharo instrumentations on top of
`opentelemetry-pharo`.

It is specifically about:

- selecting target packages, classes, and methods
- choosing an installation backend
- defining instrumentation modules
- generating spans from instrumentation hooks

## Choose A Backend First

Instrumentations share the same matching and installation model, but they do
not all subclass the same concrete class.

Choose one of these backend-specific base classes:

- `OTMetaLinkInstrumentation`
- `OTMethodProxyInstrumentation`

Both inherit the common matching/install lifecycle from `OTInstrumentation`.

### MetaLink Backend

Use `OTMetaLinkInstrumentation` when you want the mature MetaLink-based path.

Tradeoffs:

- instruments methods by injecting bytecode into their compiled representation
- generally the preferred backend for regular Pharo methods
- cannot instrument primitive methods, which execute directly in the VM
- modifies the method's bytecode, which can make debugging behavior surprising
- a method can only be instrumented once using this backend

### MethodProxy Backend

Use `OTMethodProxyInstrumentation` when you want a MethodProxy-based backend.

Tradeoffs:

- instruments methods by wrapping their execution instead of modifying
  their bytecode
- works for both bytecode methods and primitive methods
- adds an extra level of indirection on every call
- replaces the method installed in the class's `MethodDictionary` with a proxy
  that dispatches to the original method
- has different runtime and debugging behavior than bytecode instrumentation

## Organizing Instrumentations With Modules

Group related instrumentations in a subclass of `OTInstrumentationModule`.

Implement:

- `instrumentationName`
- `instrumentations`

Example:

```smalltalk
OTMyLibraryInstrumentationModule class >> instrumentationName

  ^ 'my-library'

OTMyLibraryInstrumentationModule class >> instrumentations

  ^ { OTMyLibraryRequestInstrumentation }
```

Enable and install a module:

```smalltalk
OTMyLibraryInstrumentationModule enabled: true.
OTMyLibraryInstrumentationModule install.
```

## Matching What To Instrument

All instrumentations define three matchers:

- `packageMatcher`
- `classMatcher`
- `methodMatcher`

These return `OTMatcher` instances.

Example:

```smalltalk
packageMatcher

  ^ OTMatcher name: #'MyLibrary-Core'

classMatcher

  ^ OTMatcher hierarchyOf: #MyLibraryClient

methodMatcher

  ^ OTMatcher anyName: #( connect performRequest: disconnect )
```

The installer iterates in this order:

1. matching packages
2. matching classes
3. matching methods on both instance side and class side

## Configuring Installation

Every instrumentation implements:

```smalltalk
configure: installer
```

That method configures the backend-specific installer instance.

### MetaLink Installer API

For `OTMetaLinkInstrumentation`, the installer is an `OTMetaLinkInstaller`.

Useful configuration messages include:

- `withObject`
- `withContext`
- `withSender`
- `beOneShot`

Example:

```smalltalk
configure: installer

  installer
    withObject;
    withSender
```

MetaLink hooks receive an argument array whose first element is always an
`RFMethodOperation`.

### MethodProxy Hook Shape

`OTMethodProxyInstrumentation` does not use the MetaLink event object shape.
Its hooks receive the receiver and method arguments directly.

That makes MethodProxy instrumentations simpler when you only need the runtime
receiver, argument list, and return value.

## Hook Protocol By Backend

Hooks are class-side methods: one instrumentation class serves every call of
every instrumented method, in every process. Whatever one call needs from its
enter hook in its exit hook, such as the span it started or the token of the
context it attached, is the *state of that call*. The enter hook answers it,
and the framework hands it back to the exit and exception hooks of that same
call.

Do not keep such state in class-side variables. Every process and every nested
call would share them: two requests served at once would end each other's
spans, and a method that calls itself would detach its caller's context and
end the wrong span.

Both backends follow the same rules:

- Without an enter hook, the state is `nil`.
- An enter hook that answers the instrumentation itself, as a method without
  an explicit `^` does, gives no state: the other hooks receive `nil`.
- The older hooks, without `state:`, still work: by default, the `state:`
  variants call them. This does not hold when a superclass of your
  instrumentation implements the `state:` variant: the framework runs that
  implementation, and an override of the older hook in a subclass is skipped,
  even one that calls `super`. Override the `state:` variant there instead.

### MetaLink Instrumentations

Subclass `OTMetaLinkInstrumentation` and implement:

- `onMethodEnter:`, which answers the state of the call;
- `onMethodExit:withValue:state:`, run when the method returns or is cut
  short, by an exception, a non-local return or the termination of its
  process, with a `nil` value when it did not return;
- `onMethodException:error:state:`, run once when an exception cuts the call
  short, with that exception, as the call unwinds and before the exit hook.

An exception that resumes does not cut the call short, so it does not run the
exception hook: a `Notification` that nothing handles, or a `Warning` that a
handler resumes, leaves the call running, and its signaller gets the
resumption value.

Typical shape:

```smalltalk
onMethodEnter: arguments

  "arguments first is the RFMethodOperation.
  Answer what onMethodExit:withValue:state: needs for this call."
  ^ instrumenter startRequest: arguments first method

onMethodExit: arguments withValue: returnValue state: span

  "run cleanup, add span attributes, end the span of this call"
  span end
```

The older hooks are `onMethodExit:withValue:` and `onMethodException:error:`.

### MethodProxy Instrumentations

Subclass `OTMethodProxyInstrumentation` and implement:

- `beforeExecutionWithReceiver:arguments:`, which answers the state of the
  call;
- `afterExecutionWithReceiver:arguments:returnValue:state:`, run when the
  method returns, which answers the value the instrumented method returns;
- `afterAbortedExecutionWithReceiver:arguments:state:`, run when the method is
  cut short, by an exception, a non-local return or the termination of its
  process. Without it, the after hook runs instead, with a `nil` return
  value.

Typical shape:

```smalltalk
beforeExecutionWithReceiver: receiver arguments: arguments

  "start work before the proxied method runs, and answer its state"
  ^ instrumenter startRequest: thisContext sender method

afterExecutionWithReceiver: receiver arguments: arguments returnValue: returnValue state: span

  "record data, end the span of this call, and answer the original return value"
  span end.
  ^ returnValue

afterAbortedExecutionWithReceiver: receiver arguments: arguments state: span

  span ifNotNil: [ span end ]
```

The after hook answers the value the instrumented method returns, so answer
`returnValue` unless you mean to change it. When the before or after hook
itself raises, the abnormal-exit hook still runs, but receives a `nil` state,
so that what the state holds is not cleaned up twice.

The older hooks are `afterExecutionWithReceiver:arguments:returnValue:`,
`afterAbortedExecutionWithReceiver:arguments:`, and MethodProxies' own unwind
hook `aboutToReturnWithReceiver:arguments:`, which runs, when you override it,
instead of the abnormal-exit hook.

## Using OTInstrumenter Inside An Instrumentation

Most instrumentations should define an `OTInstrumenter` in
`defineInstrumenter`.

Example:

```smalltalk
defineInstrumenter

  instrumenter := OTInstrumenter forInstrumentationNamed: 'my-library'
```

You can then use it from your hooks. To make the span current while the
method runs, so that spans started inside it become its children, attach a
context and keep the token in the state of the call:

```smalltalk
onMethodEnter: arguments

  | span |
  (instrumenter shouldStartUnder: OTSpan current request: arguments first method)
    ifFalse: [ ^ nil ].
  span := instrumenter startRequest: arguments first method.
  ^ span -> (OpenTelemetry attachContext: (OpenTelemetry currentContext withSpan: span))

onMethodException: arguments error: anException state: state

  state ifNil: [ ^ self ].
  state key recordException: anException

onMethodExit: arguments withValue: returnValue state: state

  state ifNil: [ ^ self ].
  OpenTelemetry detachContext: state value.
  state key attributeAt: 'result.class' put: returnValue class name.
  state key end
```

A `nil` state here means the span was suppressed, so the exit and exception
hooks have nothing to do. The exit hook ends the span through the state of the
call, not through `instrumenter`: uninstalling an instrumentation resets its
class-side variables, `instrumenter` included, while calls that entered before
may still be running.

Useful customization points on `OTInstrumenter` include:

- `spanNameExtractor:`
- `spanKindExtractor:`
- `spanSuppressionStrategy:`
- `contextProducer:`
- `tracerProvider:`

## Installation Lifecycle

The following classes respond to `install`, `uninstall`, and `reinstall`:

- `OTAgentInstaller` for all enabled modules in the image
- `OTInstrumentationModule` for one module
- `OTInstrumentation` subclasses for one instrumentation

Examples:

```smalltalk
OTAgentInstaller install.
OTMyLibraryInstrumentationModule reinstall.
OTMyLibraryRequestInstrumentation uninstall.
```

Uninstalling an instrumentation removes its MetaLinks or proxies, then resets
it, which clears its class-side variables. A call that entered the
instrumented method before still runs its exit hooks when it leaves, so those
hooks should rely on the state of the call rather than on class-side
variables.

## Backend Adaptability

If you expect multiple instrumentation backends to coexist over time:

- keep matching logic and span-generation policy in the shared instrumentation
  class-side protocol;
- isolate backend-specific argument handling inside the backend subclass hook
  methods;
- keep application-facing tracer, span, baggage, and exporter usage independent
  from the installation backend.

In practice, that means:

- your tracing model should talk to `OTInstrumenter`, `OTTracer`, `OTSpan`,
  and `OpenTelemetry`;
- only your installation wrapper should care whether the hook came from
  MetaLink or MethodProxy.

## Examples In This Repository

See these packages for concrete examples:

- `OpenTelemetry-Instrumentation-MetaLink-Tests`
- `OpenTelemetry-Instrumentation-MethodProxy-Tests`
