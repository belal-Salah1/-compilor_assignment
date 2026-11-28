# C-Minus Scanner (compilor_assignment)

Converting the TINY flex scanner (Louden) into a C-Minus scanner. The code is in `cminus_scanner/`.

## Status

| Part | Status |
|---|---|
| Reserved words (`else if int return void while`) | Done (Person 1) |
| Operators / special symbols | To do |
| Comments (`/* ... */`) | To do |
| Error handling | To do |
| Numbers and identifiers | Check only (TINY's rules already match) |
| Parser (yacc) and syntax tree | Later phase |

## Done: reserved words

- Replaced TINY's reserved words (`if then else end repeat until read write`) with C-Minus's: `else if int return void while`.
- Token enum, flex rules and `printToken` updated. The new words print as `reserved word: <word>`.
- `test1.cm` contains `int void if else while return`. Expected output:
  ```
  1: reserved word: int
  1: reserved word: void
  1: reserved word: if
  1: reserved word: else
  1: reserved word: while
  1: reserved word: return
  2: EOF
  ```
- The old TINY words (`then`, `read`, `repeat`, `end`) are now plain `ID`s.

### Exact lines changed (original TINY line numbers)

| File | Change |
|---|---|
| `globals.h` | Line 26: `MAXRESERVED 8` -> `6`. Line 32 (enum): `IF,THEN,ELSE,END,REPEAT,UNTIL,READ,WRITE,` -> `ELSE,IF,INT,RETURN,VOID,WHILE,` |
| `TINY.flex` | Lines 27-34 (8 rules) -> 6 rules, now lines 27-32, still before the identifier rule. Lines below shift up by 2. |
| `util.c` | Lines 18-25 (8 `case` labels) -> 6, now lines 18-23. Line 112 `static indentno` -> `static int indentno` (now line 110). Lines below 25 shift up by 2. |
| `scan.h`, `util.h`, `tiny.txt` | Unchanged |

## Still to do

- **Operators / special symbols.** TINY has `:= = < + - * / ( ) ;`. C-Minus needs `+ - * / < <= > >= == != = ; , ( ) [ ] { }`. TINY uses `:=` for assignment and `=` for equality; C-Minus uses `=` for assignment and `==` for equality, so the `ASSIGN` / `EQ` rules and their `printToken` output need rethinking.
- **Comments.** The current `{` rule is TINY's `{ ... }` comment. C-Minus comments are `/* ... */`.
- **Error handling.** Any unknown character returns `ERROR`. On Linux, a test file with Windows (CRLF) line endings prints an empty `ERROR:` for every line end, because the whitespace rule is `[ \t]+` and does not include `\r`. Either handle `\r` or keep test files LF.
- **Numbers and identifiers.** TINY's `{letter}+` and `{digit}+` already match C-Minus (identifiers are letters only, numbers are digits only), so `int2` scanning as `int` + `2` is correct. Just confirm.
- **Later phase.** Parser (yacc) and syntax tree. The TINY tree types and `printTree` in `globals.h` / `util.c` are untouched.

## Build and run (Linux)

```bash
cd cminus_scanner
flex TINY.flex
gcc -D'strcpy_s(d,n,s)=strcpy(d,s)' lex.yy.c -o scanner
mkdir -p /tmp/t && cp scanner /tmp/t/ && cp test1.cm /tmp/t/tiny.txt
cd /tmp/t && ./scanner > /dev/null; cat result.txt
```

- The `-D` flag is only needed because `strcpy_s` is Microsoft-only. On Windows use plain `gcc lex.yy.c -o scanner`.
- `%option noyywrap` is already in `TINY.flex`.
- The scanner reads `tiny.txt` from the current folder and writes the token listing to `result.txt` (not the terminal). `main()` returns 1; that is from the original code, not an error.

## Notes for teammates

- **File names.** `GLOBALS.H`, `SCAN.H`, `UTIL.C`, `UTIL.H` from the shared folder are lowercase here (`globals.h`, `scan.h`, `util.c`, `util.h`) because `TINY.flex` includes them in lowercase and Linux is case-sensitive. Case-only rename, no effect on Windows. `TINY.flex` keeps its name.
- **There is no `main.c`.** `main()` is at the bottom of `TINY.flex`. `util.c` is `#include`d into `TINY.flex`, so do not compile `util.c` separately (duplicate symbols).
- **Removed tokens.** `THEN END REPEAT UNTIL READ WRITE` no longer exist in `TokenType`. Do not reference them.
- **Avoiding merge conflicts.** We all edit the same three files. Person 1 only touched the reserved-word line of the enum (`globals.h` line 32), the reserved-word rules in `TINY.flex`, and the reserved-word cases in `printToken`. Add your tokens on other lines.
- **Rule order matters.** Keep the reserved-word rules before the identifier rule. Flex takes the longest match and, on a tie, the first rule.
- **Line endings.** The source files use Windows (CRLF) line endings. Keep them so diffs stay line-accurate.
- **Do not commit build output:** `lex.yy.c`, `scanner`, `result.txt` (there is no `.gitignore` yet).
