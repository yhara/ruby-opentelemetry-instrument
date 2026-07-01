# ruby-opentelemetry-instrument

PoC implementation of "zero-code" otel instrumentation for Ruby

## Usage

```
OTEL_SERVICE_NAME=your-service-name \
OTEL_TRACES_EXPORTER=console,otlp \
OTEL_METRICS_EXPORTER=console \
OTEL_EXPORTER_OTLP_TRACES_ENDPOINT=0.0.0.0:4317
bundle exec opentelemetry-instrument \
  rackup
```
