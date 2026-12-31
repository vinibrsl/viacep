require 'test_helper'

class ServiceTest < Minitest::Test
  def test_short_timeout_raises_timeout_error
    assert_raises(Timeout::Error) { ViaCep::Service.fetch('00000009', 0.001) }
  end

  def test_sufficient_timeout_returns_response
    response = ViaCep::Service.fetch('80210130', 5.0)
    refute_empty response
  end

  def test_invalid_cep_raises_api_request_error
    assert_raises(ViaCep::ApiRequestError) { ViaCep::Service.fetch('000000', nil) }
  end
end
