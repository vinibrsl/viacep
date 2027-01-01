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
address = ViaCep.find("13035680")
address.cep          # => "13035-680"
address.address      # => "Avenida João Jorge"
address.neighborhood # => "Vila Industrial"
address.city         # => "Campinas"
address.state        # => "SP"

ViaCep.find("13035-680") # => a ViaCep::Address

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

A CEP must contain eight digits. Address searches require a two-letter state code and city and street names of at least three characters. The optional `timeout:` is a positive number of seconds; without it, the HTTP client's defaults apply.

## Documentation

See the [API documentation on RubyDoc](https://www.rubydoc.info/gems/viacep), including [`ViaCep::Address`](https://www.rubydoc.info/gems/viacep/ViaCep/Address).

## Contributing

Fork the repository, create a branch, and open a pull request. Run the tests before submitting:

```sh
bundle install
make test
```

## License

[MIT](LICENSE)
