module Onebot
  # WebSocket连接处理部分
  module WebSocket
    class Server < Bot
      # @return [ConnectionAdapter] ws server
      attr_accessor :ws
      attr_accessor :api

      require 'rack'

      def self.websocket?(env)
        ::Async::WebSocket::Adapters::Rack.websocket?(env)
      end

      def initialize(env:, logger: nil, options: { ping: 5 }, &block)
        super
        @event_logger = Logging::EventLogger.new(logger)
        @api = API.new(nil, @event_logger)
        ping_interval = options[:ping] || options['ping']

        @rack_response = ::Async::WebSocket::Adapters::Rack.open(env) do |connection|
          Sync do |task|
            @ws = ConnectionAdapter.new(connection, url: env['PATH_INFO'], version: env['SERVER_PROTOCOL'])
            @api.ws = @ws
            @event_logger.log(['客户端', '连接', @ws.url, @ws.version], ::Logger::INFO, 'Server')

            @ws.start_writer(task)
            @ws.start_ping(task, ping_interval)

            while (message = connection.read)
              next unless message.respond_to?(:to_str)

              payload = message.to_str
              handle_raw_message(payload, task)
            end
          rescue ::EOFError, ::IOError, ::Errno::ECONNRESET, ::Errno::EPIPE => e
            @event_logger.log("连接异常关闭: #{e.message}", ::Logger::WARN, 'Server')
          ensure
            emit :close
            @event_logger.log(['客户端', '断开', @ws&.url].to_s, ::Logger::INFO, 'Server')
            @api&.fail_pending
            @ws&.close
            @ws = nil
            @api.ws = nil
          end
        end

        yield self if block_given?
      end

      def rack_response
        @rack_response
      end
    end
  end
end
