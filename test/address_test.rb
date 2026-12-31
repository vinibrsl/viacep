require 'test_helper'

class AddressTest < Minitest::Test
  def test_valid_cep_returns_address
    mock_viacep_success

    address = ViaCep::Address.new('80210130')
    refute_empty address.address
  end

  def test_invalid_length_raises_argument_error
    assert_raises(ArgumentError) { ViaCep::Address.new('000000') }
  end

  def test_nonexistent_cep_raises_api_request_error
    mock_viacep_not_found
    assert_raises(ViaCep::ApiRequestError) { ViaCep::Address.new('00000000') }
  end

  def test_nil_cep_raises_argument_error
    assert_raises(ArgumentError) { ViaCep::Address.new(nil) }
  end

  def test_short_timeout_raises_timeout_error
    mock_viacep_slow_success(delay_in_seconds: 0.01)
    assert_raises(Timeout::Error) { ViaCep::Address.new('80210130', timeout: 0.001) }
  end

  def test_sufficient_timeout_returns_address
    mock_viacep_success

    address = ViaCep::Address.new('80210130', timeout: 3.0)
    refute_empty address.address
  end
end
