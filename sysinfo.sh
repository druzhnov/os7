#!/usr/bin/env bash

set -o pipefail

show_users() {
    if ! cut -d: -f1,6 /etc/passwd | sort; then
        echo 'Не удалось получить список пользователей.' >&2
        return 1
    fi
}

show_processes() {
    if ! ps -eo pid,user,comm --sort=pid; then
        echo 'Не удалось получить список процессов.' >&2
        return 1
    fi
}

show_help() {
    cat <<'EOF'
Использование: ./sysinfo.sh [параметры]

  -u, --users        Пользователи и их домашние каталоги
  -p, --processes    Процессы, отсортированные по PID
  -h, --help         Показать справку и выйти
  -l, --log PATH     Записать обычный вывод в файл
  -e, --errors PATH  Дописать сообщения об ошибках в файл
EOF
}

check_path() {
    if [[ -z $1 || -d $1 ]] || ! (: >> "$1") 2>/dev/null; then
        printf 'Нет доступа для записи в файл: %s\n' "$1" >&2
        return 1
    fi
}

set_log() {
    check_path "$1" && exec > "$1"
}

set_errors() {
    check_path "$1" && exec 2>> "$1"
}

args=$(getopt -o uphl:e: -l users,processes,help,log:,errors: -- "$@") || exit 1
eval set -- "$args"

users=0
processes=0
help=0
log_set=0
errors_set=0

while true; do
    case "$1" in
        -u|--users) users=1; shift ;;
        -p|--processes) processes=1; shift ;;
        -h|--help) help=1; shift ;;
        -l|--log) log_path=$2; log_set=1; shift 2 ;;
        -e|--errors) errors_path=$2; errors_set=1; shift 2 ;;
        --) shift; break ;;
    esac
done

if (( errors_set )); then
    set_errors "$errors_path" || exit 1
fi

if (( log_set )); then
    set_log "$log_path" || exit 1
fi

if (( help )); then
    show_help
    exit 0
fi

if (( $# > 0 )); then
    printf 'Лишний аргумент: %s\n' "$1" >&2
    exit 1
fi

if (( users )); then
    show_users || exit 1
fi

if (( processes )); then
    show_processes || exit 1
fi
