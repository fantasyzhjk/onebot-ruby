require 'onebot-ruby'

logger = Onebot::Logging::Logger.new.set_logger_level(Logger::INFO)
api = Onebot::Http::API.new(host: '127.0.0.1', port: 5700).set_logger(logger)

api.send_group_msg(group_id: 123_456_789, message: 'Hello World')

Onebot::Core.connect url: 'ws://127.0.0.1:6700', logger: logger, options: { headers: { 'Authorization' => 'Bearer xxxxxxxxxxxx' } } do |bot|
  bot.on :logged do |_botqq|
    logger.log('我开了欸')
  end

  # 事件 data 可参考 ↓
  # https://github.com/botuniverse/onebot-11/tree/master/event

  bot.on :message do |data|
    bot.send_message(data.message, data)
  end

  bot.on :groupMessage do |data|
    bot.send_group_msg(group_id: data.group_id, message: data.message)
  end

  bot.on :privateMessage do |data|
    bot.send_private_msg(user_id: data.sender.user_id, message: data.message)
  end

  bot.on :notice do |notice_type, data|
    if notice_type == 'friend_recall'
      req = bot.get_msg(data.message_id)
      bot.send_private_msg(user_id: req.sender.user_id, message: req.message)
    end
  end

  bot.on :request do |request_type, data|
    p request_type, data
  end
end
