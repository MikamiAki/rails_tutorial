# Codespaces（またはローカル）で: make start → 3000 番を開く
.PHONY: start db stop mysql

# ビルド → 起動 → DB の作り直し（シード ＋ このブランチの database_scripts/）までを一括で行う。
# DB は毎回作り直すので、画面で作ったデータは消える
start:
	docker compose up -d --build
	$(MAKE) db

# 空の DB を作り直し、シード → このブランチの database_scripts/ を決まった順に全部当てる
db:
	docker compose exec -T -e DB_HOST=127.0.0.1 db bash /work/scripts/db-build.sh

stop:
	docker compose down

mysql:
	docker compose exec db mysql -uroot -proot app
