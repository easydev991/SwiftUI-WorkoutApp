#!/bin/sh
# Stop-хук ZCode: быстрая проверка стандартов Swift при остановке сессии
# (check-swift-standards-for-petprojects --repo, только my-tools, без сборки;
# var→let — в make check-ios). Guard command -v: без my-tools — предупреждение
# и exit 0, остановка сессии не блокируется.
if ! command -v check-swift-standards-for-petprojects >/dev/null 2>&1; then
  echo "Предупреждение: check-swift-standards-for-petprojects не найден. Установи my-tools (install.sh) — проверка стандартов пропущена." >&2
  exit 0
fi
exec check-swift-standards-for-petprojects --repo "${ZCODE_PROJECT_DIR:-.}"
