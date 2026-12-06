#!/usr/bin/env bash
# Перезаписывает два учебных index.html, если нужно изменить STUDENT_ID.
set -euo pipefail
cd "$(dirname "$0")"
student_id="${1:-morozov-7}"
if [[ ! "$student_id" =~ ^[a-z]+-[0-9]+$ ]]; then
    echo 'Укажите STUDENT_ID в формате lastname-7.' >&2
    exit 2
fi
printf 'Service A: %s\n' "$student_id" > a/index.html
printf 'Service B: %s\n' "$student_id" > b/index.html
