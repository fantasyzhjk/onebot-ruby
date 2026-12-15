module Onebot
  # WebSocket连接处理部分
  module WebSocket
    class Bot
      include EventEmitter
      # @return [Number] self QQ id
      attr_accessor :self_id

      def initialize(**args); end

      def method_missing(name, *args, &)
        return @api.send(name, *args, &) if !@api.nil? && @api.respond_to?(name)

        super
      end

      def respond_to_missing?(method_name, include_private = false)
        (!@api.nil? && @api.respond_to?(method_name)) || super
      end

      # 发送消息
      def send_message(msg, session)
        return send_group_msg(group_id: session.group_id, message: msg) if session.message_type == 'group'
        return send_private_msg(user_id: session.user_id, message: msg) if session.message_type == 'private'
      end

      private

      #  消息解析部分
      def handle_raw_message(data, task = nil)
        msg = Onebot::Payload.wrap(JSON.parse(data, symbolize_names: true))
        if msg.include?(:echo) && !msg.include?(:post_type)
          @event_logger&.data_parse(msg)
          @api&.resolve_echo(msg.echo, msg)
          return
        end

        if task
          task.async do
            dispatch_msg(msg)
          rescue ::StandardError => e
            @event_logger&.log("事件处理异常: #{e.class}: #{e.message}", ::Logger::ERROR, 'Bot')
          end
        else
          dispatch_msg(msg)
        end
      end

      def data_parse(data)
        msg = Onebot::Payload.wrap(JSON.parse(data, symbolize_names: true))
        dispatch_msg(msg)
      end

      def dispatch_msg(msg)
        @event_logger&.data_parse(msg)
        # 连接成功
        if msg.meta_event_type == 'lifecycle' && msg.sub_type == 'connect'
          @self_id = msg.self_id
          emit :logged, @self_id
        end
        #
        # 函数回调
        #
        @api&.resolve_echo(msg.echo, msg) if msg.include?(:echo) # 往API模块回调返回消息
        case msg.post_type
        #
        # 请求事件
        #
        when 'request'
          emit :request, msg.request_type, msg
          #
          # 提醒事件
          #
        when 'notice'
          emit :notice, msg.notice_type, msg
          #
          # 消息事件
          #
        when 'message'
          if msg.message_type == 'group' # 判断是否为群聊
            emit :groupMessage, msg
          else
            emit :privateMessage, msg
          end
          emit :message, msg
        end
      end
    end
  end
end
