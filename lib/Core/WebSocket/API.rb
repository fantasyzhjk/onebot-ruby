module Onebot
  # WebSocket连接处理部分
  module WebSocket
    class API
      include Onebot::Actions

      attr_accessor :queue_list, :ws

      def initialize(ws, event_logger)
        @ws = ws
        @event_logger = event_logger
        @queue_list = {}
        @queue_mutex = ::Mutex.new
        @seq = 0
      end

      private

      def send_req(action, params)
        raise 'WebSocket is not connected' if @ws.nil?

        queue = ::Queue.new
        echo = @queue_mutex.synchronize do
          @seq += 1
          id = "#{Time.now.to_f}-#{@seq}"
          @queue_list[id] = queue
          id
        end
        @ws.send({ action:, params:, echo: }.to_json)
        queue.pop
      ensure
        @queue_mutex.synchronize { @queue_list.delete(echo) } if echo
      end
    end
  end
end
