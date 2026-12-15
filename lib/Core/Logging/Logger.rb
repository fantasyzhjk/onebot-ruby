module Onebot
  module Logging
    class Logger
      # @!method stdLogger
      #   @return [Logger] 终端Logger
      # @!method fileLogger
      #   @return [Logger] 文件Logger
      # @!method logger_file
      #   @return [String] Logger文件地址
      attr_accessor :stdLogger, :fileLogger, :logger_file

      # 初始化日志
      #
      # @param logger_file [String]
      def initialize(logger_file = nil)
        @logger_file = logger_file
        @std_logger = set_logger(::Logger.new($stdout))
        @file_logger = set_logger(::Logger.new(@logger_file, 'daily')) if @logger_file
      end

      # 设置日志等级
      #
      # @param loggerLevel [String]
      def set_logger_level(logger_level)
        @std_logger.level = logger_level
        @file_logger.level = logger_level if @logger_file
        self
      end

      # 输出日志
      #
      # @param str [String]
      # @param severity [Logger::INFO, Logger::DEBUG, Logger::WARN, Logger::ERROR]
      # @param app [String]
      def log(str, severity = ::Logger::INFO, app = 'Onebot')
        @std_logger.log(severity, str, app)
        @file_logger.log(severity, str, app) if @logger_file
      end

      private

      # 设置logger
      def set_logger(logger)
        logger.level = 'INFO'
        logger.formatter = proc do |severity, datetime, progname, msg|
          if progname.nil?
            "[#{datetime.strftime('%Y-%m-%d %H:%M:%S')}][#{severity}]: #{msg.to_s.gsub(/\n/, '\n').gsub(/\r/, '\r')}\n"
          else
            "[#{datetime.strftime('%Y-%m-%d %H:%M:%S')}][#{progname}][#{severity}]: #{msg.to_s.gsub(/\n/, '\n').gsub(
              /\r/, '\r'
            )}\n"
          end
        end
        logger
      end
    end
  end
end
