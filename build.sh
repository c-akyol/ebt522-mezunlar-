#!/bin/sh
# Java sınıflarını derler ve web uygulamasını ROOT.war olarak paketler.
# Kullanım: ./build.sh     (JAVA_HOME ayarlı değilse ~/ebt522-tools içindeki JDK kullanılır)
set -e
cd "$(dirname "$0")"

if [ -z "$JAVA_HOME" ] && [ -d "$HOME/ebt522-tools/jdk-21.0.13.1+2/Contents/Home" ]; then
    JAVA_HOME="$HOME/ebt522-tools/jdk-21.0.13.1+2/Contents/Home"
fi
JAVAC="${JAVA_HOME:+$JAVA_HOME/bin/}javac"
JAR="${JAVA_HOME:+$JAVA_HOME/bin/}jar"

JDBC=lib/postgresql-42.7.15.jar
if [ ! -f "$JDBC" ]; then
    mkdir -p lib
    curl -sSL -o "$JDBC" https://repo1.maven.org/maven2/org/postgresql/postgresql/42.7.15/postgresql-42.7.15.jar
fi

rm -rf build && mkdir -p build/WEB-INF/classes/mezun build/WEB-INF/lib
cp -R web/. build/
"$JAVAC" -encoding UTF-8 --release 17 -d build/WEB-INF/classes src/mezun/*.java
cp src/mezun/schema.sql build/WEB-INF/classes/mezun/
cp -R src/mezun/ornek build/WEB-INF/classes/mezun/
cp "$JDBC" build/WEB-INF/lib/

rm -f ROOT.war
"$JAR" cf ROOT.war -C build .
echo "Hazır: $(pwd)/ROOT.war"
