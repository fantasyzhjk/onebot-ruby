module Onebot
  module WebSocket
    # Thread-safe adapter around Async::WebSocket::Connection
    class ConnectionAdapter
      attr_reader :url, :version

      def initialize(connection, url: nil, version: nil)
        @connection = connection
        @url = url
        @version = version
        @send_queue = ::Thread::Queue.new
        @reader_pipe, @writer_pipe = ::IO.pipe
        @closed = false
        @close_mutex = ::Mutex.new
      end

      def send(data)
        return if closed?

        @send_queue << data.to_s
        begin
          @writer_pipe.write_nonblock('.')
        rescue ::IO::WaitWritable, ::IOError
          nil
        end
      end

      def start_writer(task)
        task.async do
          until closed?
            until @send_queue.empty?
              msg = @send_queue.pop(true)
              @connection.send_text(msg)
              @connection.flush
            end
            break if @reader_pipe.read(1).nil?
          end
        rescue ::EOFError, ::IOError, ::Errno::EPIPE, ::Errno::ECONNRESET
          nil
        end
      end

      def start_ping(task, interval)
        return unless interval && interval.to_f > 0

        task.async do
          until closed?
            task.sleep(interval.to_f)
            break if closed?

            @connection.send_ping
            @connection.flush
          end
        rescue ::EOFError, ::IOError, ::Errno::EPIPE, ::Errno::ECONNRESET
          nil
        end
      end

      def close
        @close_mutex.synchronize do
          return if @closed

          @closed = true
        end
        @writer_pipe.close unless @writer_pipe.closed?
        @reader_pipe.close unless @reader_pipe.closed?
        @connection&.close
      rescue ::IOError
        nil
      end

      def closed?
        @close_mutex.synchronize { @closed }
      end
    end
  end
end
