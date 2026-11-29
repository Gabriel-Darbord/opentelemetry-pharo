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

### MetaLink Instrumentations

Subclass `OTMetaLinkInstrumentation` and implement:

- `onMethodEnter:`, which answers the state of the call;
- `onMethodExit:withValue:state:`, run when the method returns or exits
  through an exception;
- `onMethodException:error:state:`, run when the method exits through an
  unhandled exception.

Typical shape:

```smalltalk
onMethodEnter: arguments

  "arguments first is the RFMethodOperation.
  Answer what onMethodExit:withValue:state: needs for this call."
  ^ instrumenter startRequest: arguments first method

onMethodExit: arguments withValue: returnValue state: span

  "run cleanup, add span attributes, end the span of this call"
  instrumenter end: span
```

Without an enter hook, the state is `nil`. The older hooks
`onMethodExit:withValue:` and `onMethodException:error:` still work: the
`state:` variants call them by default.

### MethodProxy Instrumentations

Subclass `OTMethodProxyInstrumentation` and implement:

- `beforeExecutionWithReceiver:arguments:`, which answers the state of the
  call;
- `afterExecutionWithReceiver:arguments:returnValue:state:`, run when the
  method returns normally;
- `afterAbortedExecutionWithReceiver:arguments:state:`, run when the method
  exits through an exception or a non-local return.

Typical shape:

```smalltalk
beforeExecutionWithReceiver: receiver arguments: arguments

  "start work before the proxied method runs, and answer its state"
  ^ instrumenter startRequest: thisContext sender method

afterExecutionWithReceiver: receiver arguments: arguments returnValue: returnValue state: span

  "record data, end the span of this call, and answer the original return value"
  instrumenter end: span.
  ^ returnValue

afterAbortedExecutionWithReceiver: receiver arguments: arguments state: span

  instrumenter end: span
```

The after hook answers the value the instrumented method returns, so answer
`returnValue` unless you mean to change it. Without a before hook, the state
is `nil`. The older hooks `afterExecutionWithReceiver:arguments:returnValue:`
and `afterAbortedExecutionWithReceiver:arguments:` still work: the `state:`
variants call them by default.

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
  instrumenter end: state key
```

A `nil` state here means the span was suppressed, so the exit and exception
hooks have nothing to do.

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
