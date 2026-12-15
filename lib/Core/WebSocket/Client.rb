module Onebot
  # WebSocket连接处理部分
  module WebSocket
    class Client < Bot
      # @return [String] WS URL
      attr_accessor :url
      # @return [ConnectionAdapter] WS Conn
      attr_accessor :ws
      attr_accessor :api

      # 设置 WS URL
      def initialize(url: nil, logger: nil, **args)
        super
        @event_logger = Logging::EventLogger.new(logger)
        @url = url
        @api = API.new(nil, @event_logger)
      end

      # 连接 WS
      def connect(protocols = nil, options = {})
        @event_logger.log '正在连接到 ' << @url
        http_url = @url.sub(/\Aws:/i, 'http:').sub(/\Awss:/i, 'https:')
        endpoint = ::Async::HTTP::Endpoint.parse(http_url)
        headers = options[:headers] || options['headers']
        ping_interval = options[:ping] || options['ping']

        connect_options = {}
        connect_options[:protocols] = Array(protocols) if protocols
        connect_options[:headers] = headers if headers

        Sync do |task|
          ::Async::WebSocket::Client.connect(endpoint, **connect_options) do |connection|
            @ws = ConnectionAdapter.new(connection, url: @url)
            @api.ws = @ws
            @ws.start_writer(task)
            @ws.start_ping(task, ping_interval)

            while (message = connection.read)
              next unless message.respond_to?(:to_str)

              payload = message.to_str
              handle_raw_message(payload, task)
            end
          rescue ::StandardError => e
            emit :error, e
            @event_logger.log("连接错误: #{e.message}", ::Logger::ERROR, 'Client')
          ensure
            emit :close
            @event_logger.log '连接断开'
            @api&.fail_pending
            @ws&.close
            @ws = nil
            @api.ws = nil
          end
        end
      end
    end
  end
end
