#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
bison -Wall -Werror=conflicts-sr -Werror=conflicts-rr -d -v --report=state,solved parser.y
flex -o lex.yy.c lexer.l
gcc -std=gnu11 -Wall -Wextra parser.tab.c lex.yy.c semantic.c main.c -o mini_java
printf 'Build successful. Parser report: parser.output\n'
