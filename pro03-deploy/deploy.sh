#!/usr/bin/env bash
# deploy.sh — находит последнюю версию myapp и распаковывает в deploy/
set -euo pipefail

#PASSWORD="Vorop1612)"
PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"
REPO="myapp-local"
ART_URL="http://localhost:8081/artifactory"

cd "$(dirname "$0")"

latest=$(curl -fsS -u "admin:$PASSWORD" "$ART_URL/api/storage/$REPO/myapp/" \
  | python3 -c '
import json
import sys

for child in json.load(sys.stdin).get("children", []):
    if child["folder"]:
        print(child["uri"].lstrip("/"))
' \
  | sort -V \
  | tail -n 1)

if [[ -z "$latest" ]]; then
  echo "В Artifactory нет версий myapp" >&2
  exit 1
fi

echo "Последняя версия: $latest"

file="myapp-$latest.tar.gz"
work_dir=$(mktemp -d .deploy.XXXXXXXX)
trap 'rm -rf -- "$work_dir"' EXIT

curl -fsS -u "admin:$PASSWORD" -o "$work_dir/$file" \
  "$ART_URL/$REPO/myapp/$latest/$file"

mkdir "$work_dir/deploy"
tar -xzf "$work_dir/$file" -C "$work_dir/deploy"
deployed_version=$(cat "$work_dir/deploy/VERSION")

rm -rf deploy
mv "$work_dir/deploy" deploy
echo "Развёрнута версия: $deployed_version"
