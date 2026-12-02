#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p outputs
printf 'Test ID\tExpected stage\tActual stage\tExit code\tPass/Fail\n' > outputs/summary.tsv
failures=0
for source in tests/*.java; do
    id=$(basename "$source" .java)
    case "$id" in
        01_*|02_*) expected=ACCEPTED;;
        03_*|04_*) expected=LEXICAL;;
        05_*|06_*) expected=SYNTAX;;
        *) expected=SEMANTIC;;
    esac
    rc=0
    ./mini_java "$source" > "outputs/$id.txt" 2>&1 || rc=$?
    actual=UNKNOWN
    if grep -q '^Lexical analysis: FAIL' "outputs/$id.txt"; then actual=LEXICAL
    elif grep -q '^Syntax analysis: FAIL' "outputs/$id.txt"; then actual=SYNTAX
    elif grep -q '^Semantic analysis: FAIL' "outputs/$id.txt"; then actual=SEMANTIC
    elif grep -q '^Result: ACCEPTED' "outputs/$id.txt"; then actual=ACCEPTED; fi
    result=FAIL
    if [[ "$actual" == "$expected" ]] && { [[ "$expected" == ACCEPTED && "$rc" == 0 ]] || [[ "$expected" != ACCEPTED && "$rc" == 1 ]]; }; then result=PASS
    else failures=$((failures+1)); fi
    printf '%s\t%s\t%s\t%s\t%s\n' "$id" "$expected" "$actual" "$rc" "$result" >> outputs/summary.tsv
done
cat outputs/summary.tsv
printf '\nFailed tests: %d\n' "$failures"
[[ "$failures" == 0 ]]
