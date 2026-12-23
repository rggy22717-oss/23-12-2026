<?php
// Образец параметров. В официальном Docker-образе WordPress значения
// передаются через WORDPRESS_DB_* и WORDPRESS_TABLE_PREFIX в docker-compose.yml.
define('DB_NAME', getenv('WORDPRESS_DB_NAME') ?: 'wp_restore');
define('DB_USER', getenv('WORDPRESS_DB_USER') ?: 'wp_restore_user');
define('DB_PASSWORD', getenv('WORDPRESS_DB_PASSWORD') ?: '');
define('DB_HOST', getenv('WORDPRESS_DB_HOST') ?: '127.0.0.1');
define('DB_CHARSET', 'utf8mb4');
define('DB_COLLATE', '');
$table_prefix = getenv('WORDPRESS_TABLE_PREFIX') ?: 'wp_';
// Не храните реальные пароли и ключи в репозитории или отчёте.
