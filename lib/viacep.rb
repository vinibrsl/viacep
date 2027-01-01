module ViaCep
  VERSION = "2.1.0".freeze

  require_relative "viacep/address"
  require_relative "viacep/exceptions"

  # Looks up one address by CEP. The CEP can be formatted or unformatted.
  #
  # @example Look up an address with a half-second deadline
  #   ViaCep.find('01001-000', timeout: 0.5)
  #
  # @param cep [String] A CEP containing eight digits, such as '01001000'.
  # @param options [Hash] Lookup options.
  # @option options [Numeric, nil] :timeout (nil) Deadline in seconds for the
  #   HTTP request and JSON parsing. If omitted, the HTTP client's defaults apply.
  # @return [Address] The matching address.
  # @raise [ArgumentError] If the CEP is nil or does not contain exactly eight digits, or the timeout is not a positive, finite number.
  # @raise [NotFoundError] If the CEP does not exist.
  # @raise [HttpError, ConnectionError, InvalidResponseError] If the service fails.
  # @raise [RequestTimeoutError] If the lookup times out.
  def self.find(cep, options = {})
    Address.new(cep, options)
  end

  # Finds addresses by state, city, and street name.
  #
  # @param state [String] Two-letter UF code.
  # @param city [String] City name, at least three characters.
  # @param street [String] Full or partial street name, at least three characters.
  # @param timeout [Numeric, nil] Deadline in seconds for the HTTP request and
  #   JSON parsing. If omitted, the HTTP client's defaults apply.
  # @return [Array<Address>] Up to 50 matches, or an empty array if none match.
  # @raise [ArgumentError] If a search field is invalid or the timeout is not a positive, finite number.
  # @raise [HttpError, ConnectionError, InvalidResponseError] If the service fails.
  # @raise [RequestTimeoutError] If the search times out.
  def self.find_by_address(state:, city:, street:, timeout: nil)
    Service.find_by_address(state: state, city: city, street: street, timeout: timeout).map do |response|
      Address.from_response(response)
    end
  end
end
