test:
	bundle exec ruby -I test -e 'Dir["test/**/*_test.rb"].each { |file| require File.expand_path(file) }'

.PHONY: test
