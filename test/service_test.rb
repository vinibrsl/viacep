require 'test_helper'

class ServiceTest < Minitest::Test
  def test_base_url_is_not_empty
    refute_empty ViaCep::Service::BASE_URL
  end

  def test_short_timeout_raises_timeout_error
    mock_viacep_slow_success(delay_in_seconds: 0.01)
    assert_raises(Timeout::Error) { ViaCep::Service.fetch('80210130', 0.001) }
  end

  def test_sufficient_timeout_returns_response
    mock_viacep_success
    response = ViaCep::Service.fetch('80210130', 5.0)
    refute_empty response
  end

  def test_invalid_cep_raises_api_request_error
    mock_viacep_invalid_format
    assert_raises(ViaCep::ApiRequestError) { ViaCep::Service.fetch('000000', nil) }
  end
end
