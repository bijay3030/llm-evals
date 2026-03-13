.PHONY: dev setup test

dev:
	overmind start -f Procfile.dev

dev-foreman:
	foreman start -f Procfile.dev

setup:
	docker-compose up -d
	bundle install
	npm install
	rails db:create db:migrate

test:
	bundle exec rspec
	npm run test

console:
	rails console
