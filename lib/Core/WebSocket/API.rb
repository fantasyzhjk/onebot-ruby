module Onebot
  # WebSocket连接处理部分
  module WebSocket
    class API
      include Onebot::Actions

      DEFAULT_TIMEOUT = 15

      attr_accessor :queue_list, :ws, :timeout

      def initialize(ws, event_logger, timeout: DEFAULT_TIMEOUT)
        @ws = ws
        @event_logger = event_logger
        @timeout = timeout
        @queue_list = {}
        @queue_mutex = ::Mutex.new
        @seq = 0
      end

      def resolve_echo(echo, msg)
        queue = @queue_mutex.synchronize { @queue_list.delete(echo) }
        queue&.<< msg
      end

      def fail_pending(reason = 'WebSocket disconnected')
        pending = @queue_mutex.synchronize do
          list = @queue_list.values
          @queue_list.clear
          list
        end
        pending.each { |q| q << Payload.wrap({ status: 'failed', retcode: -1, wording: reason }) }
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
        res = queue.pop(timeout: @timeout)
        raise "WebSocket API timeout (#{action}, #{@timeout}s)" if res.nil?

        res
      ensure
        @queue_mutex.synchronize { @queue_list.delete(echo) } if echo
      end
    end
  end
end
