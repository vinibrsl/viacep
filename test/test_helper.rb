require 'minitest/autorun'
require 'webmock/minitest'
require_relative '../lib/viacep'
require_relative './mock/request_mocker'

class Minitest::Test
  include ViaCep::Test::RequestMocker

  def setup
    WebMock.reset!
    WebMock.disable_net_connect!
  end
end
