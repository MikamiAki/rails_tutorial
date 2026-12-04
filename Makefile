# Codespaces（またはローカル）で: make start → make db → 3000 番を開く
.PHONY: start db stop mysql

start:
	docker compose up -d --build

# 空の DB を作り直し、シード → このブランチの database_scripts/ を決まった順に全部当てる
db:
	docker compose exec -T -e DB_HOST=127.0.0.1 db bash /work/scripts/db-build.sh

stop:
	docker compose down

mysql:
	docker compose exec db mysql -uroot -proot app
