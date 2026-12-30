#!/usr/bin/env bash
# Checks password_generator.sh: lengths, characters, required kinds and errors.
set -uo pipefail
cd "$(dirname "$0")" || exit 1

gen=./password_generator.sh
failures=0
pass() { echo "ok    $1"; }
fail() { echo "FAIL  $1"; [ -n "${2:-}" ] && echo "      $2"; failures=$((failures + 1)); }

# Draws many passwords and checks every one of them
check_level() {
    local level=$1 length=$2 allowed=$3 symbols=$4 bad
    bad=$($gen "$level" -q -n 2000 | awk -v len="$length" -v allowed="^[$allowed]+\$" -v sym="$symbols" '
        length($0) != len { print "wrong length: " $0; exit }
        $0 !~ allowed     { print "bad character: " $0; exit }
        !/[a-z]/ || !/[A-Z]/ { print "missing a letter case: " $0; exit }
        sym != "" && $0 !~ ("[" sym "]") { print "no symbol: " $0; exit }
        { n++ }
        END { if (n != 2000 && !bad) print "got " n " passwords, not 2000" }')
    if [ -z "$bad" ]; then pass "$level: 2000 passwords, $length characters, every kind present"; else fail "$level" "$bad"; fi
}

check_level easy 8 'a-zA-Z' ''
check_level medium 12 'a-zA-Z.!#' '.!#'
check_level hard 20 'a-zA-Z.!#@,?^$' '.!#@,?^$'

out=$($gen medium)
if [[ "$out" =~ ^New\ Password\ is:\ .{12}$ ]]; then pass "default output has the label"; else fail "default output has the label" "$out"; fi

out=$($gen hard --length 40 -q)
if [ "${#out}" -eq 40 ]; then pass "--length changes the length"; else fail "--length changes the length" "$out"; fi

if [ "$($gen easy -n 50 -q | sort -u | wc -l)" -eq 50 ]; then pass "--count gives that many different passwords"; else fail "--count gives that many different passwords"; fi

for args in "" "weak" "easy hard" "easy -l" "easy -l abc" "easy -n 0" "hard -l 2"; do
    read -r -a argv <<< "$args"
    if out=$($gen "${argv[@]}" 2>/dev/null); then
        fail "rejects: '$args'" "exit status 0"
    elif [ -n "$out" ]; then
        fail "rejects: '$args'" "printed to stdout: $out"
    else
        pass "rejects: '${args:-no arguments}'"
    fi
done

echo
[ "$failures" -eq 0 ] && echo "All tests passed." || echo "$failures test(s) failed."
exit "$failures"
