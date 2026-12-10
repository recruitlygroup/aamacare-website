#!/usr/bin/env bash
# Runs the database tests on a throwaway local Postgres (needs postgresql-16 server binaries and root).
# Usage: sudo bash tests/db/run.sh   Each test prints lines labelled with what to expect.

HERE="$(cd "$(dirname "$0")" && pwd)"; ROOT="$HERE/../.."
pkill -u postgres postgres 2>/dev/null; sleep 1
B=/usr/lib/postgresql/16/bin; D=/tmp/pgtest; rm -rf $D; mkdir -p $D; chown postgres $D; chmod 755 $D
cp "$HERE"/*.sql "$ROOT"/supabase-*.sql /tmp/ && chmod 644 /tmp/*.sql
su postgres -c "$B/initdb -D $D/data >/dev/null 2>&1; $B/pg_ctl -D $D/data -o '-p 5499 -k /tmp' -l $D/log start >/dev/null"; sleep 2
for t in t1_portal t2_candidates t3_v2; do
  echo "=== $t ==="
  su postgres -c "psql -h /tmp -p 5499 -q -c 'drop database if exists t' -c 'create database t'"
  su postgres -c "for f in stub supabase-portal supabase-candidates supabase-v2; do psql -h /tmp -p 5499 -d t -q -v ON_ERROR_STOP=1 -f /tmp/\$f.sql 2>&1 | grep -v NOTICE; done"
  su postgres -c "psql -h /tmp -p 5499 -d t -q -f /tmp/$t.sql" 2>&1 | grep -v '^$' | grep -v '^(.* row'
done
su postgres -c "$B/pg_ctl -D $D/data stop" >/dev/null 2>&1; rm -rf $D
