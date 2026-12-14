# C-Minus Scanner (compilor_assignment)

Converting the TINY flex scanner (Louden) into a C-Minus scanner. The code is in `cminus_scanner/`.

- `original_tiny/`: the original TINY scanner files we started from.
- `report/`: the project report (`.docx`).
- `presentation/`: the slides (`.pptx` and `.pdf`).

## Status

| Part | Status |
|---|---|
| Reserved words (`else if int return void while`) | Done (Person 1) |
| Operators / special symbols | Done (Person 2) |
| `.cm` input file, program-file headers (`globals.h`, `util.c`, `scan.h`, `util.h`) | Done (Person 2) |
| Comments (`/* ... */`) | Done (added with Person 2's work) |
| Error handling | Done. Invalid characters give `ERROR`; `\r`, `\f` and `\v` are whitespace (Person 4); an unclosed comment gives an `ERROR` (Person 5) |
| Numbers and identifiers (`ID`, `NUM`) | Done and tested (Person 3). TINY's rules already match, no code change |
| Test files and screenshots | Done: tests 1-8 and screenshots 1-8 (Person 3), tests 9-10 and screenshots 9-10 (Person 4 and 5). See [TESTING.md](TESTING.md) |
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

## Done: operators, special symbols and `.cm` input

- Added the C-Minus symbols `+ - * / < <= > >= == != = ; , ( ) [ ] { }` as tokens, flex rules and `printToken` cases. Each prints as the symbol itself, e.g. `5: <=`.
- `=` is now `ASSIGN` and `==` is `EQ` (TINY had `:=` and `=`). `{` is now `LBRACE`, no longer TINY's comment start.
- Comments `/* ... */` are skipped, including multi-line ones (line numbers stay correct). `\r` is now whitespace, so CRLF test files work. Form feed `\f` and vertical tab `\v` are whitespace too (test 9).
- `main()` takes the input file as an argument (`./scanner file.cm`) instead of the fixed `tiny.txt`. `tiny.txt` is no longer read.
- Header comments in `globals.h`, `util.c`, `scan.h`, `util.h` and `TINY.flex` now say C-Minus.

### What changed

| File | Change |
|---|---|
| `globals.h` | Special-symbols line of the enum replaced with `ASSIGN, EQ, LT, LTE, GT, GTE, NEQ, PLUS, MINUS, TIMES, OVER, LPAREN, RPAREN, LBRACKET, RBRACKET, LBRACE, RBRACE, SEMI, COMMA`. Header comment. |
| `TINY.flex` | Symbol rules and the `/* ... */` rule added (before the identifier rule), TINY's `:=`, `=` and `{` rules removed, whitespace is `[ \t\r\f\v]+`, `getToken()` and `main()` rewritten. |
| `util.c` | The symbol `case` labels in `printToken` and the header comment. Nothing else. |
| `scan.h`, `util.h` | Header comment only. |

## Done: error handling

- **Invalid characters.** Any character that is not part of C-Minus (`#`, `@`, `$`, `_`, a lone `!`, quotes, ...) returns `ERROR` and the scanner carries on with the next character (test 6). `\r`, `\f` and `\v` are whitespace, not errors (test 9).
- **Unclosed comment.** `/*` now starts a flex start condition `COMMENT`, and `*/` ends it. If the file ends first, the scanner returns one `ERROR` token with the text `Unclosed comment (opened line N)`, where `N` is the line of the `/*`, then `EOF` (test 10). Lines inside the comment are still counted. Comments do not nest: `/* a /* b */` ends at the first `*/`.
- `tests/test10_unclosed_comment.cm` is `int x;` / `/* this comment never ends` / `int y;` / `y = 5;`. Expected output:
  ```
  1: reserved word: int
  1: ID, name= x
  1: ;
  5: ERROR: Unclosed comment (opened line 2)
  5: EOF
  ```
  The `ERROR` is on line 5 because that is the line the scanner has reached at the end of the file (the file ends with a newline); the message gives the line where the comment opened.

### What changed

| File | Change |
|---|---|
| `TINY.flex` | The one-line regex rule for `/* ... */` is replaced by a `COMMENT` start condition (`%x COMMENT`) with the rules `"/*"`, `<COMMENT>"*/"`, `<COMMENT>\n`, `<COMMENT>.` and `<COMMENT><<EOF>>`. Two static variables (`unclosedComment`, `commentStartLine`), an explicit `<<EOF>>` rule that returns `ENDFILE`, and `getToken()` builds the unclosed-comment message. |
| `tests/test10_unclosed_comment.cm` | New test file. |
| `screenshots/09_whitespace.png`, `screenshots/10_unclosed_comment.png` | New screenshots (see [TESTING.md](TESTING.md)). |
| `globals.h`, `scan.h`, `util.c`, `util.h` | Unchanged. `MAXTOKENLEN` is still 40. |

## Still to do

- **Long lexemes.** `tokenString` holds `MAXTOKENLEN` (40) characters, so a longer identifier or number is still one token but its printed text is cut to 40 characters (see test 8 in [TESTING.md](TESTING.md)). Only matters if the parser reads names from `tokenString`.
- **Later phase.** Parser (yacc) and syntax tree. The TINY tree types and `printTree` in `globals.h` / `util.c` are untouched.

## Build and run (Linux)

### Quick way: `run.sh`

`run.sh` builds the scanner and prints the tokens in one step:

```bash
cd cminus_scanner
./run.sh                          # scan test1.cm
./run.sh tests/test7_program.cm   # scan one file
./run.sh all                      # scan every test file
```

It rebuilds from `TINY.flex` every time, so it always runs the latest code, and it prints `result.txt` for you. It also works from the top folder (`cminus_scanner/run.sh tests/test6_errors.cm`).

### Step by step

```bash
cd cminus_scanner
flex TINY.flex
gcc -D'strcpy_s(d,n,s)=strcpy(d,s)' lex.yy.c -o scanner
./scanner test1.cm
cat result.txt
```

- The `-D` flag is only needed because `strcpy_s` is Microsoft-only. On Windows use plain `gcc lex.yy.c -o scanner`.
- `%option noyywrap` is already in `TINY.flex`.
- The scanner reads the file you pass on the command line and writes the token listing to `result.txt` in the current folder. The terminal only shows a progress line per token. With no argument or a missing file it prints a message and exits with 1.

## Notes for teammates

- **File names.** `GLOBALS.H`, `SCAN.H`, `UTIL.C`, `UTIL.H` from the shared folder are lowercase here (`globals.h`, `scan.h`, `util.c`, `util.h`) because `TINY.flex` includes them in lowercase and Linux is case-sensitive. Case-only rename, no effect on Windows. `TINY.flex` keeps its name.
- **There is no `main.c`.** `main()` and `getToken()` are at the bottom of `TINY.flex`. `util.c` is `#include`d into `TINY.flex`, so do not compile `util.c` separately (duplicate symbols).
- **Removed tokens.** `THEN END REPEAT UNTIL READ WRITE` no longer exist in `TokenType`. Do not reference them.
- **Avoiding merge conflicts.** We all edit the same three files. Person 1 only touched the reserved-word line of the enum (`globals.h` line 32), the reserved-word rules in `TINY.flex`, and the reserved-word cases in `printToken`. Person 2 replaced the special-symbols line of the enum, added the symbol and comment rules, and changed the symbol cases in `printToken`. Add your tokens on other lines.
- **Rule order matters.** Keep the reserved-word rules before the identifier rule. Flex takes the longest match and, on a tie, the first rule.
- **One flex file, no Makefile.** `TINY.flex` is the only flex file (do not rename it to `cminus.l`), and the `flex` and `gcc` commands under "Build and run" are the whole build. `run.sh` only runs those same commands.
- **Line endings.** The source files use Windows (CRLF) line endings. Keep them so diffs stay line-accurate. `run.sh` is the exception: it must keep Linux (LF) line endings, or bash cannot run it.
- **Do not commit build output:** `lex.yy.c`, `scanner`, `result.txt` (there is no `.gitignore` yet).
