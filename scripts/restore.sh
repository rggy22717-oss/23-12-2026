#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
if [[ ! -f .env ]]; then echo "Ошибка: создайте .env на основе .env.example" >&2; exit 1; fi
set -a; source .env; set +a
DUMP="${1:-}"
if [[ -z "$DUMP" || ! -f "$DUMP" ]]; then echo "Использование: bash scripts/restore.sh backups/backup.sql" >&2; exit 1; fi
if [[ "$DUMP" == *.gz ]]; then echo "Сжатый .gz дамп сначала распакуйте в backups/ и повторите запуск." >&2; exit 1; fi
if grep -Eiq '^[[:space:]]*USE[[:space:]]+' "$DUMP"; then echo "Отказ: дамп содержит USE. Проверьте и подготовьте копию дампа, предназначенную для целевой базы." >&2; exit 1; fi
if ! docker compose ps --status running db >/dev/null 2>&1; then echo "Ошибка: контейнер БД не запущен. Выполните docker compose up -d db." >&2; exit 1; fi
echo "Проверка соединения с целевой базой $DB_NAME ..."
docker compose exec -T -e MYSQL_PWD="$DB_PASSWORD" db mariadb -u"$DB_USER" -e "SELECT DATABASE(), VERSION();" "$DB_NAME" >/dev/null
echo "Начинается импорт в отдельную учебную базу $DB_NAME ..."
docker compose exec -T -e MYSQL_PWD="$DB_PASSWORD" db mariadb -u"$DB_USER" "$DB_NAME" < "$DUMP"
echo "Импорт завершён без ошибки клиента MariaDB. Далее выполните bash scripts/verify-db.sh"
