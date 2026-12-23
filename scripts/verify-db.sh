#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
[[ -f .env ]] || { echo "Нет .env"; exit 1; }
set -a; source .env; set +a
echo "Список таблиц и количество:"
docker compose exec -T -e MYSQL_PWD="$DB_PASSWORD" db mariadb -u"$DB_USER" "$DB_NAME" -e "SELECT COUNT(*) AS total_tables FROM information_schema.tables WHERE table_schema=DATABASE(); SHOW TABLES;"
echo
echo "Проверка обязательных таблиц по суффиксам posts/options/users:"
docker compose exec -T -e MYSQL_PWD="$DB_PASSWORD" db mariadb -u"$DB_USER" "$DB_NAME" -e "SELECT suffix, COUNT(t.table_name) AS found FROM (SELECT 'posts' suffix UNION ALL SELECT 'options' UNION ALL SELECT 'users') req LEFT JOIN information_schema.tables t ON t.table_schema=DATABASE() AND RIGHT(t.table_name,LENGTH(req.suffix))=req.suffix GROUP BY req.suffix;"
echo
echo "Проверка кодировки базы:"
docker compose exec -T -e MYSQL_PWD="$DB_PASSWORD" db mariadb -u"$DB_USER" -e "SELECT DEFAULT_CHARACTER_SET_NAME, DEFAULT_COLLATION_NAME FROM information_schema.SCHEMATA WHERE SCHEMA_NAME=DATABASE();" "$DB_NAME"
echo
echo "HTTP-проверка WordPress (ожидается HTTP 200/301/302 после установки или восстановления):"
curl -sS -o /dev/null -w 'HTTP %{http_code}\n' "http://localhost:${WP_PORT:-8080}/" || true
