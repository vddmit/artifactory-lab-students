#!/usr/bin/env bash
# publish.sh — упаковка и публикация артефакта с проверкой результата
# Использование: ./publish.sh <версия> [--prebuilt]

set -euo pipefail

VERSION="${1:?Использование: ./publish.sh <версия> [--prebuilt]}"
PASSWORD="Vorop1612)"
REPO="myapp-local"
ART_URL="http://localhost:8081/artifactory"
ART_NAME="myapp-$VERSION.tar.gz"

# Переходим в каталог, где находится скрипт
cd "$(dirname "$0")"

if [[ "${2:-}" == "--prebuilt" ]]; then
  if [[ ! -f "$ART_NAME" ]]; then
    echo "Ошибка публикации: архив $ART_NAME не найден в pro02-publish" >&2
    exit 1
  fi
else
  # Ищем каталог приложения
  if [[ -d "myapp" ]]; then
    APP_DIR="myapp"
  elif [[ -d "../task06-build-app/myapp" ]]; then
    APP_DIR="../task06-build-app/myapp"
  else
    echo "Ошибка: каталог myapp не найден" >&2
    exit 1
  fi

  # Обновляем версию и упаковываем приложение
  echo "print('hello from myapp v$VERSION')" > "$APP_DIR/main.py"
  echo "$VERSION" > "$APP_DIR/VERSION"
  tar -czf "$ART_NAME" -C "$APP_DIR" .
fi

# 2. Загружаем архив в Artifactory
CODE=$(curl -s -u "admin:${ART_PASSWORD:-$PASSWORD}" -o /dev/null -w "%{http_code}" \
  -T "$ART_NAME" \
  "$ART_URL/$REPO/myapp/$VERSION/$ART_NAME") || {
    echo "Ошибка соединения с Artifactory" >&2
    exit 1
  }

# 3. Проверяем HTTP-код
if [[ "$CODE" == "201" ]]; then
  echo "Опубликовано: $REPO/myapp/$VERSION/$ART_NAME"
else
  echo "Ошибка публикации: HTTP $CODE" >&2
  exit 1
fi
