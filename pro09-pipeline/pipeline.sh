#!/usr/bin/env bash
# pipeline.sh — мини-CI/CD: публикация → деплой → проверка
# Использование: ./pipeline.sh <версия>
set -euo pipefail

VERSION="${1:?Использование: ./pipeline.sh <версия>}"

cd "$(dirname "$0")"

echo "=== Этап 1: публикация $VERSION ==="
../pro02-publish/publish.sh "$VERSION" --prebuilt

echo "=== Этап 2: деплой ==="
../pro03-deploy/deploy.sh

echo "=== Этап 3: проверка ==="
ACTUAL=$(cat ../pro03-deploy/deploy/VERSION)
if [[ "$ACTUAL" == "$VERSION" ]]; then
  echo "В продуктиве версия $ACTUAL"
else
  echo "ПРОВАЛ: просили $VERSION, а развернулась $ACTUAL" >&2
  exit 1
fi
