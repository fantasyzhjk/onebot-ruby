require 'async'
require 'async/http/endpoint'
require 'async/websocket'
require 'async/websocket/adapters/rack'
require 'json'
require 'event_emitter'
require 'net/http'
require 'logger'

class Hash
  def method_missing(m, *a)
    if m.to_s =~ /=$/
      self[Regexp.last_match.pre_match] = a[0]
    elsif a.empty?
      self[m]
    else
      super
    end
  end

  def respond_to_missing?(m, include_private = false)
    m.to_s.end_with?('=') || key?(m) || super
  end
end

# 一个基于 OneBot 标准的 QQ 机器人框架
module Onebot
  module Logging
    autoload :Logger, File.expand_path('Core/Logging/Logger', __dir__)
    autoload :EventLogger, File.expand_path('Core/Logging/EventLogger', __dir__)
  end

  module WebSocket
    def self.websocket?(env)
      ::Async::WebSocket::Adapters::Rack.websocket?(env)
    end

    autoload :ConnectionAdapter, File.expand_path('Core/WebSocket/ConnectionAdapter', __dir__)
    autoload :Session, File.expand_path('Core/WebSocket/Session', __dir__)
    autoload :API, File.expand_path('Core/WebSocket/API', __dir__)
    autoload :Bot, File.expand_path('Core/WebSocket/Bot', __dir__)
    autoload :Client, File.expand_path('Core/WebSocket/Client', __dir__)
    autoload :Server, File.expand_path('Core/WebSocket/Server', __dir__)
  end

  module Http
    autoload :API, File.expand_path('Core/Http/API', __dir__)
  end

  autoload :Actions, File.expand_path('Core/Actions', __dir__)
  autoload :Core, File.expand_path('Core/Core', __dir__)
  autoload :Utils, File.expand_path('Core/Utils', __dir__)
end
