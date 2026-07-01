# - This file is intended to be loaded via RUBYOPT.
#   Note that this file may be loaded more than once.
# - TODO: split into appropreate files

require 'opentelemetry-instrumentation-all'
require 'opentelemetry/sdk'
OpenTelemetry::SDK.configure do |c|
  c.use_all
end

module OpenTelemetry
  module Instrumentation
    module Auto
      reg = OpenTelemetry::Instrumentation.registry
      PENDING_INSTS = reg.instance_variable_get(:@instrumentation) # TODO: proper way to get this
        .reject{|cls| cls.instance.installed? }
      # TODO: thread safety
      NESTING = [0]
      INSTALLING = [false]

      module HookRequire
        def require(*args, **kwargs, &block)
          print "  "*NESTING[0]
          p t: Thread.current.object_id, require: args[0], d: defined?(Rack::Response)
          NESTING[0] += 1
          ret = super
          NESTING[0] -= 1
          print "  "*NESTING[0]
          p t: Thread.current.object_id, end: args[0]

          if NESTING[0] == 0
            PENDING_INSTS.reject! do |cls|
              inst = cls.instance
              if inst.present? && !INSTALLING[0]
                INSTALLING[0] = true

                print "  "*NESTING[0]
                p t: Thread.current.object_id, found: inst.name, by: args[0], d: defined?(Rack::Response)
                OpenTelemetry::Instrumentation.registry.install([inst.name])
                INSTALLING[0] = false
                true
              else
                false
              end
            end
          end
          ret
        end

        #def require_relative(...)
        #  super
        #end
        # TODO: hook require_relative too
      end
    end
  end
end
Kernel.prepend(OpenTelemetry::Instrumentation::Auto::HookRequire)
