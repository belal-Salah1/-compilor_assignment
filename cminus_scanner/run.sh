#!/bin/bash
# Build the C-Minus scanner and show the tokens of a .cm file.
# Usage:
#   ./run.sh                        scan test1.cm
#   ./run.sh tests/test7_program.cm scan one file
#   ./run.sh all                    scan every test file
set -e

dir="$(cd "$(dirname "$0")" && pwd)"
scan() {
    local file
    file="$(realpath "$1")"
    echo "===== $(basename "$file") ====="
    (cd "$dir" && ./scanner "$file" > /dev/null && cat result.txt)
}

cd "$dir"
flex TINY.flex
gcc -D'strcpy_s(d,n,s)=strcpy(d,s)' lex.yy.c -o scanner
cd - > /dev/null

if [ "$1" = "all" ]; then
    for f in "$dir"/test1.cm "$dir"/tests/*.cm; do scan "$f"; echo; done
else
    scan "${1:-$dir/test1.cm}"
fi
