require File.expand_path('../lib/viacep', __FILE__)

Gem::Specification.new do |s|
  s.name          = 'viacep'
  s.version       = ViaCep::VERSION
  s.date          = '2018-05-02'
  s.summary       = 'Zero-dependency zipcode/CEP lookup gem for Brazilian addresses'
  s.description   = 'Zero-dependency zipcode/CEP lookup gem for Brazilian addresses'
  s.authors       = ['Vinicius Brasil (@vinibrsl)']
  s.email         = 'vini@hey.com'
  s.license       = 'MIT'
  s.homepage      = 'https://github.com/vinibrsl/viacep'

  s.require_paths = ['lib']
  s.files         = `git ls-files | grep -Ev '^(test|doc|examples|.yardoc|.github)'`.split("\n")

  s.add_development_dependency 'minitest', '>= 5.0'
  s.add_development_dependency 'webmock', '~> 3.25'
end
