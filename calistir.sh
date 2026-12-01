#!/bin/sh
# Yerel geliştirme: PostgreSQL'i (5433 portu) ve Tomcat'i (8080 portu) başlatır.
# Gerekli araçlar ~/ebt522-tools klasöründedir. Durdurmak için: ./calistir.sh dur
set -e
cd "$(dirname "$0")"
T="$HOME/ebt522-tools"
export JAVA_HOME="$T/jdk-21.0.13.1+2/Contents/Home"
export CATALINA_HOME="$T/apache-tomcat-10.1.62"
PG="$T/pg/bin"
VERI="$T/pgdata"
export DB_URL="jdbc:postgresql://localhost:5433/postgres" DB_USER=postgres DB_PASS=yerel123

if [ "$1" = "dur" ]; then
    "$CATALINA_HOME/bin/shutdown.sh" >/dev/null 2>&1 || true
    "$PG/pg_ctl" -D "$VERI" stop || true
    exit 0
fi

if [ ! -d "$VERI" ]; then
    echo "$DB_PASS" > "$T/.pgsifre"
    "$PG/initdb" -D "$VERI" -U postgres --pwfile="$T/.pgsifre" --auth=scram-sha-256 -E UTF8 --locale=C >/dev/null
    rm -f "$T/.pgsifre"
fi
if ! "$PG/pg_ctl" -D "$VERI" status >/dev/null 2>&1; then
    "$PG/pg_ctl" -D "$VERI" -o "-p 5433 -c listen_addresses=localhost" -l "$T/postgres.log" -w start
fi
./build.sh
"$CATALINA_HOME/bin/shutdown.sh" >/dev/null 2>&1 || true
sleep 1
rm -rf "$CATALINA_HOME/webapps/ROOT" "$CATALINA_HOME/webapps/ROOT.war"
cp ROOT.war "$CATALINA_HOME/webapps/ROOT.war"
"$CATALINA_HOME/bin/startup.sh" >/dev/null
echo "Site açılıyor: http://localhost:8080/   (günlük: $CATALINA_HOME/logs/catalina.out)"
