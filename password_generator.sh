#!/usr/bin/env bash
# Generates random passwords from /dev/urandom.
#
#   ./password_generator.sh <easy|medium|hard> [options]
#
# Every password has at least one lowercase letter, one uppercase letter and,
# for medium and hard, one symbol. Candidates that miss one are thrown away
# and drawn again, so every password that follows the rule is equally likely.

set -euo pipefail

# tr must work on bytes: in a UTF-8 locale the random bytes from /dev/urandom
# are not valid text, and some versions of tr (macOS) stop with an error
export LC_ALL=C

usage() {
    cat <<EOF
Usage: $(basename "$0") <easy|medium|hard> [options]

Levels:
  easy      8 characters,  letters a-z A-Z
  medium   12 characters,  letters and . ! #
  hard     20 characters,  letters and . ! # @ , ? ^ \$

Options:
  -l, --length N   use N characters instead of the level's length
  -n, --count N    print N passwords, one per line
  -q, --quiet      print only the passwords, for scripts and pipes
  -h, --help       show this help
EOF
}

die() {
    echo "$1" >&2
    echo "Run '$(basename "$0") --help' for usage." >&2
    exit 1
}

# One random password of the given length, drawn from the given characters
generateRandomPassword() {
    local length=$1 charset=$2
    # head closes the pipe once it has enough bytes, which stops tr
    tr -dc "$charset" < /dev/urandom | head -c "$length" || true
}

# True when the password has a character from every class that is required
hasEveryClass() {
    local password=$1 class
    shift
    for class in "$@"; do
        case "$password" in
            *[$class]*) ;;
            *) return 1 ;;
        esac
    done
}

is_count() {
    [[ "$1" =~ ^[0-9]+$ ]] && (( 10#$1 >= 1 && 10#$1 <= 10000 ))
}

level=""
length=""
count=1
quiet=false

while [ "$#" -gt 0 ]; do
    case "$1" in
        -h|--help)   usage; exit 0 ;;
        -q|--quiet)  quiet=true ;;
        -l|--length)
            if [ "$#" -lt 2 ] || ! is_count "$2"; then
                die "--length needs a number from 1 to 10000."
            fi
            length=$((10#$2)); shift ;;
        -n|--count)
            if [ "$#" -lt 2 ] || ! is_count "$2"; then
                die "--count needs a number from 1 to 10000."
            fi
            count=$((10#$2)); shift ;;
        easy|medium|hard)
            [ -z "$level" ] || die "Give only one level."
            level=$1 ;;
        *)
            die "Invalid Input. Please Provide Again a Valid Input (\"easy\", \"medium\", \"hard\")" ;;
    esac
    shift
done

[ -n "$level" ] || die "Invalid Input. Please Provide Again a Valid Input (\"easy\", \"medium\", \"hard\")"

# Each level: default length, the characters to draw from, the symbols it must contain
case "$level" in
    easy)   default_length=8;  symbols="" ;;
    medium) default_length=12; symbols='.!#' ;;
    hard)   default_length=20; symbols='.!#@,?^$' ;;
esac
length=${length:-$default_length}
charset="a-zA-Z$symbols"

# The classes every password must contain. In the check above, a ^ or ! first
# inside [ ] would mean "not", so the symbol class starts with the dot.
classes=("a-z" "A-Z")
if [ -n "$symbols" ]; then
    classes+=("$symbols")
fi

if (( length < ${#classes[@]} )); then
    die "A $level password needs at least ${#classes[@]} characters, one from each kind."
fi

for (( i = 0; i < count; i++ )); do
    while true; do
        password=$(generateRandomPassword "$length" "$charset")
        if hasEveryClass "$password" "${classes[@]}"; then
            break
        fi
    done
    if $quiet; then
        echo "$password"
    else
        echo "New Password is: $password"
    fi
done
