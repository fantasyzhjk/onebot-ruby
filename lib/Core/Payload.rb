module Onebot
  class Payload < ::Hash
    def self.wrap(obj)
      case obj
      when self
        obj
      when ::Hash
        payload = new
        obj.each { |k, v| payload[k] = wrap(v) }
        payload
      when ::Array
        obj.map { |item| wrap(item) }
      else
        obj
      end
    end

    def method_missing(name, *args, &block)
      key_str = name.to_s
      if key_str.end_with?('=') && args.size == 1
        self[key_str.chop.to_sym] = self.class.wrap(args[0])
      elsif args.empty? && block.nil?
        self[name]
      else
        super
      end
    end

    def respond_to_missing?(name, include_private = false)
      key_str = name.to_s
      key_str.end_with?('=') || key?(name) || super
    end
  end
end
