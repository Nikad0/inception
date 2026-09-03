#!/bin/bash
set -e #safety net return non-zero error in case of failing and stop

# Read secrets from files (Docker secrets are mounted at /run/secrets/<name>),
# not from environment variables — nothing sensitive touches `docker inspect`
# or `docker-compose.yml` this way.
DB_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)
DB_PASSWORD=$(cat /run/secrets/db_password)

# Non-secret config still comes from .env via docker-compose `environment:`
: "${MYSQL_DATABASE:?MYSQL_DATABASE not set}"
: "${MYSQL_USER:?MYSQL_USER not set}"

DATADIR=/var/lib/mysql

# Only initialize on the *first* container start — the data volume persists,
# so on subsequent starts this directory already has content.
if [ ! -d "${DATADIR}/mysql" ]; then
    echo "Initializing MariaDB data directory..."
    mariadb-install-db --user=mysql --datadir="${DATADIR}" > /dev/null

    # Start mariadbd temporarily, in the background, to run setup SQL against it
    mariadbd --user=mysql --datadir="${DATADIR}" --skip-networking=0 &
    pid="$!"

    # Wait for it to actually be ready before sending SQL
    until mariadb -uroot -e "SELECT 1" >/dev/null 2>&1; do
        sleep 1
    done

    mariadb -uroot <<-EOSQL
        CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;

        -- Regular WordPress DB user
        CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
        GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';

        -- Root/admin user password + lock down remote root access properly
        ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';

        FLUSH PRIVILEGES;
EOSQL

    # Stop the temporary instance cleanly before handing off to the real one
    mariadb-admin -uroot -p"${DB_ROOT_PASSWORD}" shutdown
    wait "$pid"
fi

echo "Starting MariaDB..."
exec mariadbd --user=mysql --datadir="${DATADIR}"