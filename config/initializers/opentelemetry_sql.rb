# frozen_string_literal: true

ActiveSupport::Notifications.subscribe('sql.active_record') do |name, started, finished, id, payload|
  next if payload[:name] == 'SCHEMA'
  next if payload[:cached]

  parent_span = OpenTelemetry::Trace.current_span

  next unless parent_span.context.valid?

  tracer = OpenTelemetry.tracer_provider.tracer('swolercise.database')

  sql = payload[:sql].to_s
  operation = sql.strip.split(/\s+/, 2).first.to_s.upcase

  span = tracer.start_span(
    "PostgreSQL #{operation}",
    kind: :client,
    start_timestamp: started,
    attributes: {
      'db.system' => 'postgresql',
      'db.operation' => operation,
      'rails.query.name' => payload[:name].to_s
    }
  )

  span.finish(end_timestamp: finished)
end
