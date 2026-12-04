#!/usr/bin/env bash
# 使い捨ての DB を作り直す: 空の DB → シード → database_scripts/ を決まった順に全部当てる。
# 順番: database_scripts/ORDER の昔のファイル（skip は飛ばす）→ 一覧に無い YYYYMMDD_*.sql を名前の順。
# migrate_prod_truncate_data.sql は当てない。当てられない SQL があれば、そのファイル名を出して止まる。
set -euo pipefail
cd "$(dirname "$0")/.."

DB_HOST=${DB_HOST:-db}
DB_NAME=${DB_NAME:-app}
DIR=database_scripts
EXCLUDE=migrate_prod_truncate_data.sql
mysql_() { MYSQL_PWD=${DB_PASSWORD:-root} mysql -h"$DB_HOST" -uroot "$@"; }

# DB が起きるまで待つ（最大 90 秒）
for i in $(seq 1 90); do mysql_ -e 'select 1' >/dev/null 2>&1 && break; [ "$i" = 90 ] && { echo "db-build: DB に接続できません" >&2; exit 1; }; sleep 1; done

mysql_ -e "DROP DATABASE IF EXISTS \`$DB_NAME\`; CREATE DATABASE \`$DB_NAME\`;"
echo "db-build: シード"
mysql_ "$DB_NAME" < docker/mysql/seed.sql

apply() {
  if mysql_ "$DB_NAME" < "$DIR/$1"; then echo "  当てた: $1"
  else echo "db-build: 失敗: $1（ここで止めました）" >&2; exit 1; fi
}

listed=$(grep -v '^#' "$DIR/ORDER" | awk 'NF{print $1}')
while IFS=$'\t' read -r f mark; do
  case "$f" in ''|\#*) continue ;; esac
  [ -f "$DIR/$f" ] || { echo "db-build: ORDER にあるファイルがありません: $f" >&2; exit 1; }
  if [ "${mark:-}" = skip ]; then echo "  飛ばす: $f（シードに入っている）"; else apply "$f"; fi
done < "$DIR/ORDER"

for path in $(ls "$DIR"/*.sql | sort); do
  f=$(basename "$path")
  [ "$f" = "$EXCLUDE" ] && { echo "  除外: $f"; continue; }
  grep -qxF "$f" <<<"$listed" && continue
  [[ "$f" =~ ^[0-9]{8}_ ]] || { echo "db-build: 名前の決まり（YYYYMMDD_）に合わず、ORDER にも無いファイル: $f" >&2; exit 1; }
  apply "$f"
done

echo "db-build: できたテーブル: $(mysql_ -N "$DB_NAME" -e 'SHOW TABLES' | tr '\n' ' ')"
