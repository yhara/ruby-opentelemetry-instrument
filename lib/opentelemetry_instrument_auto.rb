# This file is intended to be loaded via RUBYOPT.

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
      INSTALLING = [false]

      module HookRequire
        def require(*args, **kwargs, &block)
          ret = super
          if caller.any?{|s| s.end_with?("in 'Kernel.require'")}
            # this is a nested require call; do nothing
          else
            PENDING_INSTS.reject! do |cls|
              inst = cls.instance
              if inst.present? && !INSTALLING[0]
                INSTALLING[0] = true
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
      end
    end
  end
end
Kernel.prepend(OpenTelemetry::Instrumentation::Auto::HookRequire)
