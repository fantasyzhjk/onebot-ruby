module Onebot
  # 共享 OneBot 11 标准 API 接口（通过元编程批量定义，HTTP 与 WebSocket 共用）
  module Actions
    ONEBOT11_ACTIONS = {
      # 消息相关
      send_private_msg: %i[user_id message auto_escape],
      send_group_msg: %i[group_id message auto_escape],
      send_msg: %i[message_type user_id group_id message auto_escape],
      delete_msg: %i[message_id],
      get_msg: %i[message_id],
      get_forward_msg: %i[id],
      send_like: %i[user_id times],

      # 群管理
      set_group_kick: %i[group_id user_id reject_add_request],
      set_group_ban: %i[group_id user_id duration],
      set_group_anonymous_ban: %i[group_id anonymous anonymous_flag flag duration],
      set_group_whole_ban: %i[group_id enable],
      set_group_admin: %i[group_id user_id enable],
      set_group_anonymous: %i[group_id enable],
      set_group_card: %i[group_id user_id card],
      set_group_name: %i[group_id group_name],
      set_group_leave: %i[group_id is_dismiss],
      set_group_special_title: %i[group_id user_id special_title duration],

      # 请求处理
      set_friend_add_request: %i[flag approve remark],
      set_group_add_request: %i[flag sub_type type approve reason],

      # 信息获取
      get_login_info: [],
      get_stranger_info: %i[user_id no_cache],
      get_friend_list: [],
      get_group_info: %i[group_id no_cache],
      get_group_list: [],
      get_group_member_info: %i[group_id user_id no_cache],
      get_group_member_list: %i[group_id],
      get_group_honor_info: %i[group_id type],

      # 媒体 / 凭证 / 状态
      get_cookies: %i[domain],
      get_csrf_token: [],
      get_credentials: %i[domain],
      get_record: %i[file out_format],
      get_image: %i[file],
      can_send_image: [],
      can_send_record: [],
      get_status: [],
      get_version_info: [],
      set_restart: %i[delay],
      clean_cache: []
    }.freeze

    def self.included(base)
      base.extend(ClassMethods)
    end

    module ClassMethods
      # 按声明的 action 名与参数列表自动生成 snake_case API 方法
      # 支持两种传参：
      #   1) 关键字参数: api.send_group_msg(group_id: 123, message: 'hi')
      #   2) 位置参数:   api.get_msg(123) / api.set_group_name(123, 'new')
      def def_onebot_action(action, param_names = [])
        define_method(action) do |*args, **kwargs|
          params = build_action_params(param_names, args, kwargs)
          call_api(action, params)
        end
      end
    end

    ONEBOT11_ACTIONS.each do |action, param_names|
      define_method(action) do |*args, **kwargs|
        params = build_action_params(param_names, args, kwargs)
        call_api(action, params)
      end
    end

    # 通用 OneBot API 调用入口
    def call_api(action, params = {})
      ret = send_req(action.to_s, params.compact)
      ok = api_ok?(ret)
      if ok
        api_logger&.log "API #{action} 调用成功"
      else
        code = ret[:retcode] || ret[:msg]
        wording = ret[:wording] || ret[:message]
        api_logger&.log "API #{action} 调用失败 (code=#{code}, wording=#{wording})", Logger::WARN
      end
      ret[:data]
    end

    # 兜底支持扩展接口（如 NapCat / Lagrange 自定义 snake_case action）
    def method_missing(name, *args, **kwargs, &block)
      if name.match?(/\A[a-z][a-z0-9_]*\z/) && args.empty?
        return call_api(name, kwargs)
      end

      super
    end

    def respond_to_missing?(name, include_private = false)
      name.match?(/\A[a-z][a-z0-9_]*\z/) || super
    end

    private

    def build_action_params(param_names, args, kwargs)
      return args.first.dup if args.size == 1 && args.first.is_a?(Hash) && kwargs.empty?

      params = {}
      args.each_with_index do |val, idx|
        key = param_names[idx]
        raise ArgumentError, "unexpected positional argument ##{idx + 1}" if key.nil?

        params[key] = val
      end
      params.merge!(kwargs)
      params
    end

    def api_ok?(ret)
      ret.is_a?(Hash) && ret[:status] == 'ok'
    end

    def api_logger
      @logger || @event_logger
    end
  end
end
