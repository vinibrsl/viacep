require 'test_helper'

class ErrorTest < Minitest::Test
  def test_invalid_cep_is_actionable
    error = assert_raises(ArgumentError) { ViaCep.find('123') }
    assert_match(/8 digits/, error.message)
  end

  def test_invalid_address_search_is_actionable
    error = assert_raises(ArgumentError) do
      ViaCep.find_by_address(state: 'São Paulo', city: 'São Paulo', street: 'Praça da Sé')
    end
    assert_match(/two-letter UF/, error.message)
  end

  def test_invalid_timeout_is_actionable
    error = assert_raises(ArgumentError) { ViaCep.find('01001000', timeout: 0) }
    assert_match(/positive, finite/, error.message)
  end

  def test_missing_cep_is_distinct_from_service_failure
    error = assert_raises(ViaCep::NotFoundError) { ViaCep.find('00000000') }
    assert_kind_of ViaCep::ApiRequestError, error
    assert_match(/00000000/, error.message)
  end

  def test_http_failure_preserves_status
    error = assert_raises(ViaCep::HttpError) { ViaCep.find('00000003') }
    assert_kind_of ViaCep::ApiRequestError, error
    assert_equal 503, error.http_status
    assert_match(/HTTP 503/, error.message)
  end

  def test_network_failure_says_to_check_connectivity
    error = assert_raises(ViaCep::ConnectionError) { ViaCep.find('00000010') }
    assert_match(/connectivity/, error.message)
  end

  def test_network_timeout_preserves_timeout_error
    error = assert_raises(ViaCep::RequestTimeoutError) { ViaCep.find('00000009', timeout: 0.001) }
    assert_kind_of Timeout::Error, error
    assert_match(/timeout/, error.message)
  end

  def test_invalid_json_is_not_a_missing_cep
    assert_raises(ViaCep::InvalidResponseError) { ViaCep.find('00000005') }
  end

  def test_empty_response_is_reported
    assert_raises(ViaCep::InvalidResponseError) { ViaCep.find('00000006') }
  end

  def test_unexpected_cep_response_is_reported
    assert_raises(ViaCep::InvalidResponseError) { ViaCep.find('00000007') }
  end

  def test_address_without_cep_is_reported
    assert_raises(ViaCep::InvalidResponseError) { ViaCep.find('00000008') }
  end

  def test_unexpected_search_response_is_reported
    assert_raises(ViaCep::InvalidResponseError) do
      ViaCep.find_by_address(state: 'SP', city: 'São Paulo', street: 'Rua Inválida')
    end
  end

  def test_search_result_without_cep_is_reported
    assert_raises(ViaCep::InvalidResponseError) do
      ViaCep.find_by_address(state: 'SP', city: 'São Paulo', street: 'Rua Sem Cep')
    end
  end
end
