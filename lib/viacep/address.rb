require_relative 'service'

module ViaCep
  class Address
    attr_reader :cep, :address, :complement, :unit, :neighborhood, :city, :state, :state_name, :region, :ibge, :gia, :ddd, :siafi, :raw_response

    def self.from_response(response) # :nodoc:
      new(response.fetch('cep'), response: response)
    end

    #
    # Initializes an instance of ViaCep::Address and fetches the CEP using the external API.
    #
    # @example Fetch a CEP
    #   ViaCep::Address.new('80210130')
    #   #=> #<ViaCep::Address:0x00007fe52a8a0568 @cep="80210-130", @address="Rua José Ananias Mauad", @neighborhood="Jardim Botânico", @city="Curitiba", @state="PR", @ibge="4106902", @gia="">
    #
    # @example Fetch a CEP with a formatted string
    #   ViaCep::Address.new('80210-130')
    #   #=> #<ViaCep::Address:0x00007fe52a8a0568 @cep="80210-130", @address="Rua José Ananias Mauad", @neighborhood="Jardim Botânico", @city="Curitiba", @state="PR", @ibge="4106902", @gia="">
    #
    # @param [String] cep The CEP to be fetched.
    # @option options [Integer] :timeout The timeout in seconds to the request.
    #
    # @raise [ArgumentError] If the CEP is nil, has the wrong number of digits, or the timeout is not positive and finite.
    # @raise [NotFoundError] If the CEP does not exist.
    # @raise [ApiRequestError] If the service or its response fails.
    # @raise [RequestTimeoutError] If the request times out.
    #
    # @return [ViaCep::Address]
    #
    def initialize(cep, options = {})
      if cep.nil?
        raise ArgumentError, 'CEP cannot be nil; provide an eight-digit CEP'
      end

      cep = cep.to_s.delete('^0-9')

      if cep.length != 8
        raise ArgumentError, 'CEP must have 8 digits (for example, 01001000 or 01001-000)'
      end

      response = options[:response] || Service.fetch(cep, options[:timeout])
      fill_from response
    end

    private

    def fill_from(response) # :nodoc:
      @raw_response = response.transform_values { |value| value.is_a?(String) ? value.dup.freeze : value }.freeze
      response = @raw_response
      @cep          = response['cep']
      @address      = response['logradouro']
      @complement   = response['complemento']
      @unit         = response['unidade']
      @neighborhood = response['bairro']
      @city         = response['localidade']
      @state        = response['uf']
      @state_name   = response['estado']
      @region       = response['regiao']
      @ibge         = response['ibge']
      @gia          = response['gia']
      @ddd          = response['ddd']
      @siafi        = response['siafi']
    end
  end
end
