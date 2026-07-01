OTEL_SERVICE_NAME=your-service-name \
OTEL_TRACES_EXPORTER=console \
OTEL_METRICS_EXPORTER=console \
  bundle exec opentelemetry-instrument rackup\
  #../exe/opentelemetry-instrument rackup\
