require 'test_helper'

class AddressTest < Minitest::Test
  def test_valid_cep_returns_address
    address = ViaCep::Address.new('80210130')
    refute_empty address.address
  end

  def test_invalid_length_raises_argument_error
    assert_raises(ArgumentError) { ViaCep::Address.new('000000') }
  end

  def test_nonexistent_cep_raises_api_request_error
    assert_raises(ViaCep::ApiRequestError) { ViaCep::Address.new('00000000') }
  end

  def test_nil_cep_raises_argument_error
    assert_raises(ArgumentError) { ViaCep::Address.new(nil) }
  end

  def test_short_timeout_raises_timeout_error
    assert_raises(Timeout::Error) { ViaCep::Address.new('00000009', timeout: 0.001) }
  end

  def test_sufficient_timeout_returns_address
    address = ViaCep::Address.new('80210130', timeout: 3.0)
    refute_empty address.address
  end
end
