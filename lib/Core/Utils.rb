module Onebot
  # 工具类
  module Utils
    module_function

    def http_post(url, body)
      http = Net::HTTP.new(url.host, url.port)
      http.use_ssl = (url.scheme == 'https')
      request = Net::HTTP::Post.new(url.request_uri, 'Content-Type' => 'application/json')
      request.body = body
      http.request(request).body
    end

    # 消息转义: & -> &amp;, [ -> &#91;, ] -> &#93;
    def cq_escape(msg)
      msg.to_s.gsub('&', '&amp;').gsub('[', '&#91;').gsub(']', '&#93;')
    end

    # 消息反转义: &amp; -> &, &#91; -> [, &#93; -> ]
    def cq_unescape(msg)
      msg.to_s.gsub('&amp;', '&').gsub('&#91;', '[').gsub('&#93;', ']')
    end

    # CQ码解析, 将字符串格式转换成 Onebot v11 的消息段数组格式
    def cq_parse(cqmsg)
      msgary = []
      cqary = cqmsg.scan(/\[CQ:(.*?),(.*?)\]/m)
      is_code = false
      i = 0
      temp = ''
      cqmsg.each_char do |c|
        if c == '['
          msgary << { type: 'text', data: { text: cq_unescape(temp) } } unless temp.empty?
          temp = ''
          is_code = true
          next
        elsif c == ']' && is_code
          data = {}
          cqary[i][1].split(',').each do |kv|
            k, v = kv.split('=', 2)
            data[k.to_sym] = v
          end
          msgary << { type: cqary[i][0], data: data }
          i += 1
          is_code = false
          next
        end
        temp << c unless is_code
      end
      msgary << { type: 'text', data: { text: cq_unescape(temp) } } unless temp.empty?
      msgary
    end
  end
end
