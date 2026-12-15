module Onebot
  # OneBot标准API
  # [OneBot文档] (https://github.com/howmanybots/onebot)
  #
  # Example:
  #   Onebot::Http::API.new.get_image(file: '...')
  module Http
    class API
      include Onebot::Actions

      # @return [URI] HTTP API链接
      attr_accessor :url

      # (初始化) 设置API地址
      #
      # @param host [String]
      # @param port [Number]
      def initialize(host: '127.0.0.1', port: 5700)
        @url = URI::HTTP.build(host: host, port: port)
        @logger = Logging::EventLogger.new
      end

      def set_logger(logger)
        @logger = Logging::EventLogger.new(logger)
        self
      end

      private

      def send_req(action, params)
        req_url = @url.dup
        req_url.path = "/#{action}"
        Onebot::Payload.wrap(JSON.parse(Utils.http_post(req_url, params.to_json), symbolize_names: true))
      end
    end
  end
end
