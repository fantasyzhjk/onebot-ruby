# OneBot x Ruby!

[![Badge](https://img.shields.io/badge/OneBot-11-black)](https://onebot.dev/)
[![Gem Version](https://badge.fury.io/rb/ruby-cqhttp.svg)](https://badge.fury.io/rb/ruby-cqhttp)
[![yard docs](https://img.shields.io/badge/yard-docs-blue.svg)](https://www.rubydoc.info/gems/ruby-cqhttp)

![图标](https://raw.githubusercontent.com/fantasyzhjk/onebot-ruby/main/icon.png)

一个基于 OneBot 标准的 QQ 机器人框架

用 Ruby 写 QQ 机器人！

## 使用

安装：

```bash
gem install ruby-cqhttp
```

或者在 `Gemfile` 中添加：

```ruby
gem 'ruby-cqhttp'
```

然后运行：

```bash
bundle install
```

## 示例

```ruby
require 'onebot-ruby'

logger = Onebot::Logging::Logger.new.set_logger_level(Logger::INFO) # 如果需要 logger 可以直接建立
api = Onebot::Http::API.new.set_logger(logger)

Onebot::Core.connect url: 'ws://127.0.0.1:6700', logger: logger do |bot|
  bot.on :logged do |_bot_qq|
    logger.log('我开了欸')
  end

  bot.on :message do |data|
    logger.log('我收到消息了欸')
    # 复读
    bot.send_message(data.message, data)
  end

  # 获取并发出好友撤回的消息
  bot.on :notice do |notice_type, data|
    if notice_type == 'friend_recall'
      req = bot.get_msg(data.message_id)
      bot.send_private_msg(user_id: req.sender.user_id, message: req.message)
    end
  end

  # 自动同意群邀请和好友请求
  bot.on :request do |request_type, data|
    if request_type == 'group'
      api.set_group_add_request(flag: data.flag, sub_type: data.sub_type, approve: true) if data.sub_type == 'invite'
    elsif request_type == 'friend'
      api.set_friend_add_request(flag: data.flag, approve: true)
    end
  end
end
```

**具体使用方法请查看 examples**
