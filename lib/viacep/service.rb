require 'net/http'
require 'uri'
require 'json'
require 'timeout'
require_relative 'exceptions'

module ViaCep
  class Service # :nodoc: all
    BASE_URL = 'https://viacep.com.br/ws'.freeze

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
    # @raise [ViaCep::ApiRequestError] This is raised when the external API is down or the CEP does not exist.
    # @raise [Timeout::Error] This is raised when the timeout argument is specified and the request timed out.
    #
    # @return [Hash]
    #
    def self.fetch(cep, timeout)
      response = get_json("#{BASE_URL}/#{cep}/json", timeout)

      if response['erro']
        raise ApiRequestError, "The server responded with HTTP 200 could not process the request"
      end

      response
    end

    def self.find_by_address(state:, city:, street:, timeout: nil)
      unless state.is_a?(String) && state.match?(/\A[A-Za-z]{2}\z/)
        raise ArgumentError, 'State must be a two-letter UF code'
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

      get_json("#{BASE_URL}/#{path}/json/", timeout)
    end

    def self.get_json(url, timeout)
      Timeout.timeout(timeout) do
        response = Net::HTTP.get_response(URI(url))

        unless response.code == '200'
          raise ApiRequestError, "The server responded with HTTP #{response.code}"
        end

        JSON.parse(response.body)
      end
    end
    private_class_method :get_json
  end
end
