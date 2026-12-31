require 'test_helper'

class SearchTest < Minitest::Test
  SEARCH_URL = 'https://viacep.com.br/ws/SP/S%C3%A3o%20Paulo/Pra%C3%A7a%20da%20S%C3%A9/json/'.freeze

  def test_finds_one_address_by_cep
    mock_viacep_success

    address = ViaCep.find('13035680', timeout: 3.0)

    assert_instance_of ViaCep::Address, address
    assert_equal '13035-680', address.cep
  end

  def test_returns_matching_addresses
    stub_request(:get, SEARCH_URL).to_return(body: JSON.generate([
      { 'cep' => '01001-000', 'logradouro' => 'Praça da Sé', 'localidade' => 'São Paulo', 'uf' => 'SP' },
      { 'cep' => '01001-001', 'logradouro' => 'Praça da Sé', 'localidade' => 'São Paulo', 'uf' => 'SP' }
    ]))

    matches = ViaCep.find_by_address(state: 'sp', city: 'São Paulo', street: 'Praça da Sé')

    assert_equal ['01001-000', '01001-001'], matches.map(&:cep)
    assert_instance_of ViaCep::Address, matches.first
    assert_equal 'Praça da Sé', matches.first.address
    assert_equal 'São Paulo', matches.first.city
    assert_equal 'SP', matches.first.state
  end

  def test_returns_an_empty_array_when_no_address_matches
    stub_request(:get, SEARCH_URL).to_return(body: '[]')

    assert_empty ViaCep.find_by_address(state: 'SP', city: 'São Paulo', street: 'Praça da Sé')
  end

  def test_rejects_invalid_search_fields
    assert_raises(ArgumentError) { ViaCep.find_by_address(state: 'São Paulo', city: 'São Paulo', street: 'Praça da Sé') }
    assert_raises(ArgumentError) { ViaCep.find_by_address(state: 'SP', city: 'SP', street: 'Praça da Sé') }
    assert_raises(ArgumentError) { ViaCep.find_by_address(state: 'SP', city: 'São Paulo', street: 'Sé') }
  end

  def test_raises_timeout_error_when_address_search_takes_too_long
    stub_request(:get, SEARCH_URL).to_return do
      sleep 0.05
      { body: '[]' }
    end

    assert_raises(Timeout::Error) do
      ViaCep.find_by_address(state: 'SP', city: 'São Paulo', street: 'Praça da Sé', timeout: 0.001)
    end
  end

  def test_raises_api_request_error_when_the_server_is_unavailable
    stub_request(:get, SEARCH_URL).to_return(status: 503)

    assert_raises(ViaCep::ApiRequestError) do
      ViaCep.find_by_address(state: 'SP', city: 'São Paulo', street: 'Praça da Sé')
    end
  end
end
