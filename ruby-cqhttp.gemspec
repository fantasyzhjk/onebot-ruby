Gem::Specification.new do |s|
  s.name = 'ruby-cqhttp'
  s.version = '0.3.1'
  s.summary = '一个基于 OneBot 标准的 QQ 机器人框架'
  s.description = '一个基于 OneBot 标准的 QQ 机器人框架'
  s.authors = ['fantasyzhjk']
  s.email = 'fantasyzhjk@outlook.com'
  s.platform = Gem::Platform::RUBY
  s.homepage = 'https://github.com/fantasyzhjk/onebot-ruby'
  s.license = 'MIT'
  s.required_ruby_version = '>= 3.1.0'

  s.extra_rdoc_files = %w[README.md]
  s.rdoc_options     = %w[--main README.md --markup markdown]
  s.require_paths    = %w[lib]

  s.files = %w[LICENSE README.md] + Dir.glob('lib/**/*.rb')

  s.add_runtime_dependency 'async-websocket', '~> 0.30'
  s.add_runtime_dependency 'event_emitter', '~> 0.2'
  s.add_runtime_dependency 'json', '>= 2.6'
  s.add_runtime_dependency 'logger', '>= 1.5'

  s.add_development_dependency 'puma', '>= 6.0'
  s.add_development_dependency 'rack', '>= 3.0'
end
