# Changelog

## Unreleased

- Pharo 9 is supported, and verified in CI. The baseline loads there the
  compatibility packages it loads on Pharo 10, which bring what Pharo 10 and
  11 lack. Without them, an OTLP export over HTTP failed to encode its
  payload, because Pharo 9 has no `ZnUtils class>>#defaultJSONWriter`. A
  package loaded on Pharo 9 only adds `VirtualMachine>>#operatingSystemName`,
  which the OTLP exporters read before they use TLS file options.

## v1.6.0

Follows OpenTelemetry specification v1.64.0.

- Prometheus and OpenMetrics output writes `le` and `quantile` label values as
  OpenMetrics canonical numbers: `le="1.0"` instead of `le="1"`, and
  `le="1e-05"` instead of `le="1.0e-5"`. A series scraped before and after
  this version may change its identity in a store that does not normalize
  these labels.
- The `target_info` metric of Prometheus and OpenMetrics output holds the
  resource attributes only. It also had `job` and `instance` labels, which
  only exporters that aggregate several targets add.
- Prometheus and OpenMetrics output writes a sample or exemplar value that is
  neither an integer nor a float, such as a fraction, as a float, and writes
  an infinite value as `+Inf` or `-Inf`. It wrote `(1/2)` or
  `Float infinity`, which a scrape rejects.
- TraceState keeps an unknown `ot` sub-key whose value is empty, such as
  `x:` in `ot=th:c;x:`. It dropped the whole `ot` entry. The letters of an
  `ot` value are ASCII only, as the specification defines; others were
  accepted.
- `OTZipkinSpanExporter` is deprecated. The specification no longer defines
  the Zipkin exporter, so it keeps following the v1.63.0 text, with
  `OTEL_TRACES_EXPORTER=zipkin` and the `OTEL_EXPORTER_ZIPKIN_*` variables.
  Export OTLP instead, to Zipkin's OTLP ingestion or to a Collector.

## v1.5.0

- A process keeps the current context it set while other processes set
  theirs, or preempt it as it does. They all shared the table of current
  contexts without a lock, so a process could read a context it had detached,
  another process's or none, and in Pharo 10 an OpenTelemetry call could raise
  `SubscriptOutOfBounds`. An image that loads this version over an earlier one
  keeps the contexts its processes set.
- In Pharo 10, the table of current contexts drops the context of a process
  that ended once the process is collected. It kept every one.
- Instrumentation hooks pass per-call state. What `onMethodEnter:` or
  `beforeExecutionWithReceiver:arguments:` answers is handed back to the new
  `onMethodExit:withValue:state:` and `onMethodException:error:state:`
  (MetaLink), or `afterExecutionWithReceiver:arguments:returnValue:state:` and
  `afterAbortedExecutionWithReceiver:arguments:state:` (MethodProxy), for the
  same call, also when it is cut short. Keep a call's span and context token
  there instead of in class-side variables, which every process and every
  nested call shares. A hook that answers the instrumentation itself, as one
  without an explicit return does, gives no state. The older hooks still work,
  since the `state:` variants call them by default, unless a superclass
  implements the `state:` variant.
- The MetaLink exception hook runs once, when an exception cuts the call
  short, with that exception, as the call unwinds. It ran for every exception
  signalled through the call, resumed ones included, so an instrumentation
  that records exceptions marked as failed a method that signalled a
  notification nothing handles and then returned. `onMethodException:error:`
  changes the same way.
- Without an abnormal-exit hook, a MethodProxy-backed call that is cut short
  runs the after hook with a nil return value, its `state:` variant included.
  When the before or after hook itself raises, the abnormal-exit hook receives
  a nil state, so that what the state holds is not cleaned up twice.
- Every proxy of OpenTelemetry installs its own deactivator, which finds its
  flags where the traps of OpenTelemetry keep them rather than where
  MethodProxies keeps its own, and an instrumentation with both a before and
  an after hook installs `OTMethodProxyBeforeAfter` instead of
  `MpMethodProxy`. Terminating a process inside a method instrumented with
  only an abnormal-exit hook runs that hook, which a `SubscriptOutOfBounds`
  skipped.
- Uninstalling an instrumentation removes its MetaLinks or proxies before it
  resets the instrumentation, so no call runs its hooks after the reset.

## v1.4.0

Follows OpenTelemetry specification v1.63.0.

- `OTSpanBuilder>>spanType:` gives a span a type, which `OTSpan>>spanType`
  answers (development). A type that is not a letter followed by at most 254
  letters, digits, `_` or `.` logs an error, and the span starts without it.
  OTLP has no field for it.
- An instrument whose advice holds `OptIn: true` produces no metric data
  unless a view enables it, and `OTMetricView>>enabled:` enables or disables a
  stream (development). Declarative configuration reads `enabled/development`
  on a view's stream. Advice whose `OptIn` is not a boolean is left out with a
  warning.
- `OTEL_METRIC_EXPORT_MAX_BATCH_SIZE` and the declarative periodic reader's
  `max_export_batch_size` set the reader's largest export batch.
- A histogram point without a sum, which only another producer can make, has
  no `_sum` sample in a Prometheus scrape and no `sum` field in OTLP. Both
  wrote 0.

## v1.3.2

- An image started from its saved file drops the log records its batch
  processors were saved with, and stops the export it was saved in the middle
  of, as it does for spans. Every start of the saved image exported them
  again, under whatever settings it had then.
- An image started from its saved file drops the measurements its meter
  providers were saved with. Every start of the saved image exported them
  again: a cumulative sum counted them once more each time, from the start
  time of the session that saved it, and a delta covered the time the image
  was not running. Each reader counts every instrument as collected at the
  start, and a periodic reader stops the export it was saved in the middle of
  and starts its interval again.
- An image that quits waits a second at most for its batch log processors to
  export what they queued, and drops the rest, and as long for its meter
  providers' readers to export what they collect, as it does for its spans.
  One that goes on after saving keeps them for after.
- A meter provider keeps a measurement only until every reader has collected
  it, and none without a reader. It kept every measurement for as long as the
  image ran, and each collection aggregated them all again. A cumulative
  stream now adds each collection's measurements to the points it kept from
  the last, one per attribute set; a delta stream keeps nothing. A reader
  collects the measurements recorded after it was added, and an
  `OTInMemoryMetricReader` returns those recorded since its last collection.
- A periodic metric reader exports nothing when no metric has a data point,
  and leaves out the metrics without one. It sent an empty request at every
  interval, flush and shutdown in which no metric had one.

## v1.3.1

- Every failed OTLP export holds the exporter back, whatever its status. A
  400, 401, 404, 413, 500 or a redirect, which is not followed, made a request
  for every batch and held nothing back; such a status is not retried, and now
  warns. Any 2xx status is a successful export, and a wait ends with the
  session of the image it began in.
- Trace and span identifiers come from the SDK's own generator, seeded at its
  first use in each session of the image from the operating system's random
  device where there is one, the clock and where the image is. Pharo's shared
  generator is seeded at each start from the milliseconds since the VM started
  and an identity hash, both nearly the same at every start of a saved image,
  so an image started again from the same file repeated its identifiers.
- The default diagnostic logger is built again in each session of the image,
  at the `OTEL_LOG_LEVEL` the image starts with: one saved with the image kept
  the level of the session that built it, and printed what `none` silences.
- The default diagnostic logger flushes standard output after each message.
  The VM buffers it when it goes to a file or a pipe, so a warning, such as a
  failed export's, appeared only once the buffer filled, and never from a VM
  that was killed. A message that cannot be written, as to a pipe whose reader
  is gone or a closed terminal, is dropped, and so is one a logger's sink fails
  to take: writing a diagnostic never fails.
- An error raised while a batch processor's or the periodic metric reader's
  background loop notes an error is dropped as well, instead of ending the
  loop, which in a headless image quit the image.
- Spans or log records that end at once in several processes start one flush
  process: each could start its own, and those not kept outlived their
  processor.

## v1.3.0

- A failed OTLP export holds the exporter back: the batches that follow are
  dropped at once, without a request, for 5 s, doubling with each further
  failure up to 2 min, or as long as a `Retry-After` asks within that; a
  successful export resets it. A batch retries at most three times, not six.
- An error in a batch processor's or the periodic metric reader's background
  loop drops that batch instead of ending the loop, which in a headless image
  quit the image. Spans that fail to encode are dropped.
- HTTP exporters no longer follow redirects, which carried the configured
  headers, `Authorization` included, to wherever the redirect pointed.
- The batch span processor keeps its instances in a weak registry, so saving
  and starting the image no longer walk the heap.
- The gRPC exporters make no request while the image is saved.

## v1.2.2

- Close an exporter's connection when a request fails, and every exporter's
  connection before the image is saved, holding requests back until it runs
  again. A connection saved in the image kept a TLS session whose handle was
  stale once the image started again; finalizing it failed, which stopped a
  headless image as it started.
- An image that quits waits a second at most for its queued spans, and drops
  the rest; one that goes on after saving keeps its queue for after. Saving
  waited for every queued batch, retries included, up to the export timeout.
- An image started from its saved file stops the export it was saved in the
  middle of and drops the spans it was saved with. They were exported at its
  next start, under whatever settings it had then, and the start waited for it.

## v1.2.1

- Read the environment through `OSEnvironment current`, since Pharo 14
  deprecates `Smalltalk os environment` and the Deprecation could stop the code
  reading a variable, such as a configured provider's first span.
- Report the SDK's version as `telemetry.sdk.version` and in the OTLP
  exporter's User-Agent; both said `dev`.

## v1.2.0

- Support Pharo 10 and 11, through compatibility packages that backport what
  the code uses from Pharo 11 and 12.
- Read system attributes with `Smalltalk vm getSystemAttribute:`, since Pharo 14
  deprecates `Smalltalk getSystemAttribute:` and the Deprecation could fail the
  code starting a span.
- Apply the Zipkin exporter's timeout in milliseconds, as
  `OTEL_EXPORTER_ZIPKIN_TIMEOUT` and the declarative `timeout` give it; it was
  handed to the HTTP client as seconds.

## OpenTelemetry specification v1.62.0

Advances the v1.58.0 baseline through the v1.59.0, v1.60.0,
v1.61.0, and v1.62.0 specification changes for the features this SDK ships.
This does not add profiles, entity startup, composable view matching, or
Prometheus native histogram protocols.

### Pharo support

- Support Pharo 12, 13, 14, and 15; develop and collect coverage on Pharo 14.
- Keep the pinned MethodProxies dependency working with the checked-in trap
  methods and correct removal of hidden method aliases.
- Load PharoBackwardCompatibility for APIs introduced after Pharo 13, including
  exception stack trace printing.
- Temporarily carry the localized Reflectivity sender fix from Pharo
  [#20118](https://github.com/pharo-project/pharo/pull/20118) and
  [#20119](https://github.com/pharo-project/pharo/pull/20119) on Pharo 14/15.
  Remove that compatibility package when supported images contain the fix.

### v1.59.0

- Restrict environment propagation names to normalized ASCII names. Document
  initialization-time extraction and per-child environment copies.
- Check the existing composable sampler implementation against the amended
  specification and reference vectors.

### v1.60.0

- Add programmatic OTLP request and response limits, defaulting to 64 MiB and
  4 MiB, across traces, logs, and metrics over HTTP JSON, HTTP protobuf, and
  gRPC. Check requests before sending and reject oversized responses without
  retry, including while reading/decompressing HTTP bodies and reading gRPC DATA.

### v1.61.0

- Add `attributeValueDepthLimit:` to `OTSpanLimits` and `OTLogRecordLimits`,
  defaulting to 64. Replace nested arrays/maps beyond the limit with `nil`.
  Apply span limits to events and links; log bodies, resources, and metrics
  retain their separate semantics.
- Verify ordered metric batching, independent per-batch deadlines, and
  continued processing after an earlier batch fails or times out.

### v1.62.0

- Make sampler cleanup idempotent under repeated/concurrent shutdown and stop
  built-in samplers from executing sampling logic once shutdown begins.
- Skip processor `onEnding:` calls after the processor starts shutdown.
- Flush pending metric batches and the exporter before periodic-reader shutdown,
  combining failure/timeout results while still attempting exporter shutdown.
- Bound the entire OTLP batch export, including encoding, lock acquisition,
  attempts, and retry delays, while respecting earlier caller deadlines.
  A zero timeout disables the overall deadline; native I/O timeouts still apply.
- Convert HTTP timeout units to Zinc seconds and use one-shot connections so
  Zinc connection recovery cannot swallow timeout notifications. This disables
  HTTP keep-alive reuse until the underlying recovery behavior is corrected.
- Encode non-OTLP nested values and attribute collections as JSON, preserving
  scalar types and escaping strings in Zipkin annotations and Prometheus labels.
- Warn and skip unrecognized declarative resource detectors; missing exporter
  and other plugin components remain errors.
