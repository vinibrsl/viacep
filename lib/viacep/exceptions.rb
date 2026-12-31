require 'timeout'

module ViaCep
  class Error < StandardError; end
  class ApiRequestError < Error; end

  class NotFoundError < ApiRequestError; end
  class ConnectionError < ApiRequestError; end
  class InvalidResponseError < ApiRequestError; end

  class HttpError < ApiRequestError
    attr_reader :http_status

    def initialize(status, message)
      @http_status = status
      super(message)
    end
  end

  class RequestTimeoutError < Timeout::Error; end
end
