require 'webmock'
require 'json'

module ViaCepMock
  ADDRESS = JSON.generate(
    'cep' => '13035-680', 'logradouro' => 'Avenida João Jorge',
    'complemento' => 'lado par', 'unidade' => '', 'bairro' => 'Vila Industrial',
    'localidade' => 'Campinas', 'uf' => 'SP', 'estado' => 'São Paulo',
    'regiao' => 'Sudeste', 'ddd' => '19', 'siafi' => '6291', 'future_field' => 'available'
  ).freeze

  SEARCH = JSON.generate([
    { 'cep' => '01001-000', 'logradouro' => 'Praça da Sé', 'complemento' => 'lado ímpar',
      'unidade' => '', 'localidade' => 'São Paulo', 'uf' => 'SP', 'estado' => 'São Paulo',
      'regiao' => 'Sudeste', 'ddd' => '11', 'siafi' => '7107' },
    { 'cep' => '01001-001', 'logradouro' => 'Praça da Sé', 'localidade' => 'São Paulo', 'uf' => 'SP' }
  ]).freeze

  ROUTES = {
    '/ws/13035680/json' => [200, ADDRESS],
    '/ws/80210130/json' => [200, ADDRESS],
    '/ws/00000000/json' => [200, '{"erro":true}'],
    '/ws/00000001/json' => [400, ''],
    '/ws/00000003/json' => [503, ''],
    '/ws/00000005/json' => [200, '<html>unavailable</html>'],
    '/ws/00000006/json' => [200, ''],
    '/ws/00000007/json' => [200, '[]'],
    '/ws/00000008/json' => [200, '{"logradouro":"Praça da Sé"}'],
    '/ws/00000009/json' => [200, ADDRESS, 0.05],
    '/ws/000000/json' => [400, ''],
    '/ws/SP/S%C3%A3o%20Paulo/Pra%C3%A7a%20da%20S%C3%A9/json/' => [200, SEARCH],
    '/ws/SP/S%C3%A3o%20Paulo/Sem%20Resultado/json/' => [200, '[]'],
    '/ws/SP/S%C3%A3o%20Paulo/Rua%20Demorada/json/' => [200, '[]', 0.05],
    '/ws/SP/S%C3%A3o%20Paulo/Rua%20Indispon%C3%ADvel/json/' => [503, ''],
    '/ws/SP/S%C3%A3o%20Paulo/Rua%20Inv%C3%A1lida/json/' => [200, '{"erro":true}'],
    '/ws/SP/S%C3%A3o%20Paulo/Rua%20Sem%20Cep/json/' => [200, '[{"logradouro":"Praça da Sé"}]']
  }.freeze

  def self.install
    WebMock.enable!
    WebMock.disable_net_connect!
    WebMock.stub_request(:get, %r{\Ahttps://viacep\.com\.br/ws/}).to_return do |request|
      path = request.uri.path
      raise SocketError, 'unreachable' if path == '/ws/00000010/json'

      status, body, delay = ROUTES.fetch(path) { raise "Unexpected ViaCEP request: #{path}" }
      sleep delay if delay
      { status: status, body: body }
    end
  end
end
