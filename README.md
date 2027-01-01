# viacep

A Ruby gem for looking up Brazilian addresses through [ViaCEP](https://viacep.com.br/). It has no runtime dependencies and supports CEP lookup, address search, and optional request timeouts.

## Installation

Add the gem to your Gemfile:

```ruby
gem "viacep"
```

Then run `bundle install`. Or install it directly with `gem install viacep`.

## Usage

```ruby
require "viacep"

# Look up a CEP, with or without the hyphen.
address = ViaCep.find("01001000")
address.cep          # => "01001-000"
address.address      # => "Praça da Sé"
address.neighborhood # => "Sé"
address.city         # => "São Paulo"
address.state        # => "SP"
address.state_name   # => "São Paulo"
address.region       # => "Sudeste"
address.complement   # => "lado ímpar"
address.unit         # => ""
address.ddd          # => "11"
address.siafi        # => "7107"
address.raw_response["estado"] # => "São Paulo"

ViaCep.find("01001-000") # => a ViaCep::Address

# Set a timeout in seconds when you need one.
ViaCep.find("13035-680", timeout: 0.5)

# No CEP? Search by state, city, and street instead.
matches = ViaCep.find_by_address(state: "SP", city: "São Paulo", street: "Praça da Sé")
matches.first.address # => "Praça da Sé"

# Handle a missing CEP, timeout, or service failure.
begin
  ViaCep.find("00000000", timeout: 0.5)
rescue ViaCep::NotFoundError
  puts "CEP not found"
rescue ViaCep::RequestTimeoutError
  puts "Lookup timed out"
rescue ViaCep::HttpError => error
  warn "ViaCEP returned HTTP #{error.http_status}"
rescue ViaCep::ApiRequestError => error
  warn "ViaCEP request failed: #{error.message}"
end
```

`ViaCep.find_by_address` returns up to 50 `ViaCep::Address` objects, or an empty array when nothing matches. It also accepts `timeout:`. You can use `ViaCep::Address.new("13035-680")` for CEP lookup, too.

The new fields map to ViaCEP's `complemento`, `unidade`, `estado`, `regiao`, `ddd`, and `siafi` response keys. They return `nil` when the service omits them. `raw_response` provides a read-only snapshot of the JSON response, including fields without a dedicated reader.

A CEP must contain eight digits. Address searches require a two-letter state code and city and street names of at least three characters. The optional `timeout:` is a positive number of seconds; without it, the HTTP client's defaults apply.

## Documentation

See the [API documentation on RubyDoc](https://www.rubydoc.info/gems/viacep), including [`ViaCep::Address`](https://www.rubydoc.info/gems/viacep/ViaCep/Address). RBS signatures for the public API are included in `sig/`.

## Contributing

Fork the repository, create a branch, and open a pull request. Run the tests before submitting:

```sh
bundle install
make test
```

## License

[MIT](LICENSE)
