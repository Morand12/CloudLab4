#!/usr/bin/env bash
# Проверяет рабочую систему и возвращает B в запущенное состояние.
set -euo pipefail
cd "$(dirname "$0")"
mode="${1:-}"
student_id="${2:-morozov-7}"
case "$mode" in
    manual|compose) ;;
    *) echo 'Использование: bash verify.sh manual|compose [STUDENT_ID]' >&2; exit 2 ;;
esac
docker=(sudo docker)
if [[ "$mode" == compose ]]; then
    manager=("${docker[@]}" compose)
    service_b=b
    "${manager[@]}" ps
else
    manager=("${docker[@]}")
    service_b=vnc-b
fi
"${docker[@]}" ps --filter name=vnc-a --filter name=vnc-b
"${docker[@]}" network inspect vnc-net \
    --format 'Network {{.Name}}: {{range .Containers}}{{.Name}} {{end}}'
port_a=http://127.0.0.1:1234
port_b=http://127.0.0.1:4321
expect_a="Service A: $student_id"
expect_b="Service B: $student_id"

check() {
    local expected="$1"
    shift
    local actual
    # nginx может несколько секунд запускаться после docker start.
    for ((attempt=1; attempt<=10; attempt++)); do
        if actual=$("$@" 2>/dev/null) && [[ "$actual" == "$expected" ]]; then
            printf 'OK: %s\n' "$actual"
            return 0
        fi
        sleep 1
    done
    printf 'FAIL: ожидалось «%s», получено «%s»\n' "$expected" "$actual" >&2
    return 1
}

check "$expect_a" curl -fsS --noproxy '*' --max-time 2 "$port_a"
check "$expect_b" curl -fsS --noproxy '*' --max-time 2 "$port_b"
check "$expect_b" "${docker[@]}" exec vnc-a wget -T 2 -qO- http://vnc-b

"${manager[@]}" stop "$service_b"
# Даже если одна из следующих проверок упадёт, снова запускаем B.
trap '"${manager[@]}" start "$service_b" >/dev/null' EXIT
check "$expect_a" curl -fsS --noproxy '*' --max-time 2 "$port_a"
if curl -fsS --noproxy '*' --max-time 2 "$port_b" >/dev/null 2>&1; then
    echo 'FAIL: B отвечает после остановки.' >&2
    exit 1
fi
echo 'OK: после остановки B его порт недоступен, A отвечает.'

"${manager[@]}" start "$service_b"
trap - EXIT
check "$expect_a" curl -fsS --noproxy '*' --max-time 2 "$port_a"
check "$expect_b" curl -fsS --noproxy '*' --max-time 2 "$port_b"
check "$expect_b" "${docker[@]}" exec vnc-a wget -T 2 -qO- http://vnc-b
echo "PASS: $mode"
