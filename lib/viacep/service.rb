require 'net/http'
require 'uri'
require 'json'
require 'timeout'
require 'openssl'
require_relative 'exceptions'

module ViaCep
  class Service # :nodoc: all
    BASE_URL = 'https://viacep.com.br/ws'.freeze
    @base_url = BASE_URL

    class << self
      attr_accessor :base_url
    end

    #
    # Fetches the ViaCEP API to request a CEP.
    #
    # @example Fetch a CEP with no timeout.
    #   ViaCep::Service.fetch('80210130', nil)
    #   #=> {"cep"=>"80210-130", "logradouro"=>"Rua José Ananias Mauad", "complemento"=>"", "bairro"=>"Jardim Botânico", "localidade"=>"Curitiba", "uf"=>"PR", "unidade"=>"", "ibge"=>"4106902", "gia"=>""}
    #
    # @example Fetch a CEP with a timeout of 30 seconds.
    #   ViaCep::Service.fetch('80210130', 30)
    #   #=> {"cep"=>"80210-130", "logradouro"=>"Rua José Ananias Mauad", "complemento"=>"", "bairro"=>"Jardim Botânico", "localidade"=>"Curitiba", "uf"=>"PR", "unidade"=>"", "ibge"=>"4106902", "gia"=>""}
    #
    # @param [String] cep The CEP to be fetched.
    # @param [Integer, nil] timeout The timeout in seconds for the request to be finished.
    #
    # @raise [NotFoundError] If the CEP does not exist.
    # @raise [ApiRequestError] If the service or its response fails.
    # @raise [RequestTimeoutError] If the request times out.
    #
    # @return [Hash]
    #
    def self.fetch(cep, timeout)
      response = get_json("#{base_url}/#{cep}/json", timeout)

      unless response.is_a?(Hash)
        raise InvalidResponseError, 'ViaCEP returned an unexpected CEP response; retry later'
      end

      if response['erro']
        raise NotFoundError, "CEP #{cep} was not found; check the CEP and try again"
      end

      unless response['cep'].is_a?(String)
        raise InvalidResponseError, 'ViaCEP returned an address without a CEP; retry later'
      end

      response
    end

    def self.find_by_address(state:, city:, street:, timeout: nil)
      unless state.is_a?(String) && state.match?(/\A[A-Za-z]{2}\z/)
        raise ArgumentError, 'State must be a two-letter UF code (for example, SP)'
      end

      unless city.is_a?(String) && city.length >= 3
        raise ArgumentError, 'City must have at least 3 characters'
      end

      unless street.is_a?(String) && street.length >= 3
        raise ArgumentError, 'Street must have at least 3 characters'
      end

      path = [state.upcase, city, street].map do |segment|
        URI.encode_www_form_component(segment).gsub('+', '%20')
      end.join('/')

      results = get_json("#{base_url}/#{path}/json/", timeout)
      unless results.is_a?(Array) && results.all? { |item| item.is_a?(Hash) && item['cep'].is_a?(String) }
        raise InvalidResponseError, 'ViaCEP returned an unexpected address search response; retry later'
      end

      results
    end

    def self.get_json(url, timeout)
      unless timeout.nil? || (timeout.is_a?(Numeric) && timeout.real? && timeout.positive? && timeout.finite?)
        raise ArgumentError, 'Timeout must be a positive, finite number of seconds'
      end

      Timeout.timeout(timeout) do
        response = Net::HTTP.get_response(URI(url))

        unless response.code == '200'
          status = response.code.to_i
          raise HttpError.new(status, "ViaCEP returned HTTP #{status}; check the request or service availability")
        end

        unless response.body.is_a?(String)
          raise InvalidResponseError, 'ViaCEP returned an empty response; retry later'
        end

        JSON.parse(response.body)
      end
    rescue Timeout::Error
      raise RequestTimeoutError, 'ViaCEP request timed out; retry with a larger timeout or check connectivity'
    rescue SocketError, SystemCallError, EOFError, IOError, OpenSSL::SSL::SSLError => error
      raise ConnectionError, "Could not connect to ViaCEP (#{error.class}); check connectivity and retry"
    rescue JSON::ParserError
      raise InvalidResponseError, 'ViaCEP returned invalid JSON; retry later'
    end
    private_class_method :get_json
  end
end
