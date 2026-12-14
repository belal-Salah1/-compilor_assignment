# Testing the C-Minus scanner (Person 3)

Test files: `cminus_scanner/test1.cm` and `cminus_scanner/tests/test2_*.cm` to `test10_*.cm`.
Screenshots: `screenshots/`.

## Scanner part: identifiers (ID) and numbers (NUM)

TINY's rules already match C-Minus, so **no scanner code was changed**. They were checked with tests 3, 4 and 7:

```
letter      [a-zA-Z]
identifier  {letter}+      -> ID
digit       [0-9]
number      {digit}+       -> NUM
```

- An identifier is letters only, and C-Minus is case-sensitive (`IF` and `Int` are IDs, not reserved words).
- A number is digits only. Leading zeros are kept in the text (`007`). A sign or a decimal point is not part of a number.
- Letters and digits never join: `abc123` is `ID abc` + `NUM 123`, and `12abc` is `NUM 12` + `ID abc`.
- Flex takes the longest match, so `whilex` is one ID and not `while` + `x`.

## What each token type is tested by

| Token type | Tested in |
|---|---|
| Reserved words `else if int return void while` | 1, 7 |
| `ID` | 3, 7 |
| `NUM` | 4, 7 |
| Symbols `+ - * / < <= > >= == != = ; , ( ) [ ] { }` | 2, 7 |
| `ERROR` (illegal characters) | 3, 4, 6 |
| `EOF` | every test |
| Comments `/* ... */` (skipped, no token) | 5, 7 |
| Whitespace: blank, tab, `\r`, `\f`, `\v` (skipped, no token) | 9 |
| Unclosed comment: `/*` with no `*/` before the end of the file (one `ERROR` token) | 10 |

## How the screenshots were made

Each screenshot shows the input file (`cat -n`; `cat -nA` in screenshot 9, so tabs, carriage returns, form feed and vertical tab show as `^I`, `^M`, `^L`, `^K`), the scanner run, and the scanner's `result.txt`. The text comes from running the real scanner built with the commands under "Run it yourself". It is drawn in a window that looks like VS Code's integrated terminal and captured with headless Chrome, so it is not a capture of a live window. The `> /dev/null` in each command only hides the progress messages the scanner also prints to the terminal (a start line, one line per token, and an end line). The token list itself is in `result.txt`. In screenshot 7 the list is shown with `pr -3 -t -w 120 result.txt`, which prints the same list in three columns so it fits on one screen.

## The screenshots

### 1. Reserved words: `test1.cm`
![reserved words](screenshots/01_reserved_words.png)

The file is `int void if else while return`. All six come out as `reserved word: <word>`. `EOF` is on line 2 because the file ends with a newline, so the scanner has moved to line 2 when it reaches the end.

### 2. Symbols: `tests/test2_symbols.cm`
![symbols](screenshots/02_symbols.png)

All 19 symbols, each printed as itself. `<=`, `>=`, `==` and `!=` are single tokens, not two (`<` then `=`). A lone `=` is the assignment symbol and `==` is equality, the opposite of TINY.

### 3. Identifiers: `tests/test3_identifiers.cm`
![identifiers](screenshots/03_identifiers.png)

| Line | Input | Result | Why |
|---|---|---|---|
| 1-3 | `x`, `count`, `Total` | `ID` | Plain identifiers |
| 4-6 | `IF`, `Int`, `WHILE` | `ID` | Reserved words are lower case only |
| 7 | the alphabet | one `ID` | Long identifier, one token |
| 8-10 | `whilex`, `ifelse`, `returned` | one `ID` each | Longest match beats the shorter reserved word |
| 11 | `int2` | `reserved word: int` + `NUM 2` | Digits are not part of an identifier |
| 12 | `x1` | `ID x` + `NUM 1` | Same reason |
| 13 | `a_b` | `ID a`, `ERROR: _`, `ID b` | `_` is not a C-Minus character |

### 4. Numbers: `tests/test4_numbers.cm`
![numbers](screenshots/04_numbers.png)

| Line | Input | Result | Why |
|---|---|---|---|
| 1-5 | `0`, `7`, `42`, `007`, `123456` | `NUM` | `007` keeps its leading zeros in the text |
| 6 | `12abc` | `NUM 12` + `ID abc` | Number stops at the first letter |
| 7 | `abc123` | `ID abc` + `NUM 123` | Identifier stops at the first digit |
| 8 | `3+4` | `NUM`, `+`, `NUM` | No spaces needed |
| 9 | `-5` | `-` + `NUM 5` | The minus is its own token, not part of the number |
| 10 | `3.14` | `NUM 3`, `ERROR: .`, `NUM 14` | C-Minus has no decimal numbers |
| 11-12 | `a[10]`, `x=5;` | normal tokens | Numbers inside other code |

### 5. Comments: `tests/test5_comments.cm`
![comments](screenshots/05_comments.png)

Only the identifiers `a b c d e f g x y` and the `/` come out. No token is printed for any comment.
- `c` is reported on line 4: the comment starts on line 2, and the scanner still counts its lines, so line numbers stay correct.
- `/**/` and `/***/` are valid empty comments.
- `/* ** / still inside */` does not end early at `** /`, so `f` is found on line 6.
- Code inside a comment (`if (x != 0) { y = 1; }`) is ignored.
- `x / y` on line 8 is still a division, not a comment.

### 6. Illegal characters: `tests/test6_errors.cm`
![errors](screenshots/06_errors.png)

Each bad character gives `ERROR: <character>` and the scanner carries on with the rest of the line.
- Line 1-3: `# @ $ % & ^ ~ ?` are not C-Minus characters.
- Line 4: `|`, `||` and `&&` are not C-Minus operators, so each character is its own `ERROR`.
- Line 5: a lone `!` is an error, but `!=` is fine (test 2).
- Line 6: `_name` is `ERROR: _` then `ID name`.
- Line 7: `:=` (TINY's assignment) is now `ERROR: :` then `=`.
- Line 8: quote characters are errors (C-Minus has no strings or characters), so `"text"` is `ERROR`, `ID`, `ERROR`.

### 7. A full program: `tests/test7_program.cm`
![full program](screenshots/07_full_program.png)

A small C-Minus program that uses all 6 reserved words, IDs, NUMs and all 19 symbols: 125 tokens, `EOF` on line 17. `result.txt` has one token per line. The screenshot prints it with `pr -3 -t -w 120 result.txt` so it appears in three columns. The line number of every token matches the source line shown above it.

### 8. Length limit: `tests/test8_limits.cm`
![length limit](screenshots/08_length_limit.png)

A 45-letter identifier and a 45-digit number are each still **one token** (`ID` and `NUM`), but the printed text is cut to the first 40 characters. This is TINY's `MAXTOKENLEN 40` (`scan.h`), which sizes `tokenString`. It is a known limit, not changed here. It matters later only if the parser reads names from `tokenString`.

### 9. Whitespace: `tests/test9_whitespace.cm`
![whitespace](screenshots/09_whitespace.png)

The file mixes blanks, a tab (`^I`), CRLF line endings (`^M$`), a form feed (`^L`, `\f`) and a vertical tab (`^K`, `\v`) between the identifiers `a b c d e f g`. The result is seven `ID` tokens and no `ERROR`, with `a` and `b` on line 1, `c` on line 2, `d e f` on line 3, `g` on line 4 and `EOF` on line 5. Before `\f` and `\v` were added to the `whitespace` rule, each of them came out as `ERROR`.

### 10. Unclosed comment: `tests/test10_unclosed_comment.cm`
![unclosed comment](screenshots/10_unclosed_comment.png)

The comment opened on line 2 never ends, so everything after `/*` is part of it, including `int y;` and `y = 5;`. Only the tokens before it come out (`int`, `x`, `;`), then one `ERROR: Unclosed comment (opened line 2)` and `EOF`. The comment text produces no tokens. The `ERROR` and `EOF` are on line 5 because the scanner counted the 4 lines of the file (it ends with a newline) while skipping the comment, while the message says where the comment opened.

Other inputs that were checked by hand: `/*`, `/* abc *` and `/*/` are unclosed (`ERROR`, then `EOF`). `a /* x **/ b` is closed, so only `a` and `b` come out. `a /* x */ b /* never closed` gives `a`, `b`, then the error. In `a /* x /* y */ z */ b` the comment ends at the first `*/` (comments do not nest), so `z`, `*` and `/` come out as tokens.

## Run it yourself

The quick way is `run.sh`, which builds the scanner and prints the tokens:

```bash
cd cminus_scanner
./run.sh tests/test3_identifiers.cm   # one test
./run.sh all                          # all tests, one after the other
```

Or step by step:

```bash
cd cminus_scanner
flex TINY.flex
gcc -D'strcpy_s(d,n,s)=strcpy(d,s)' lex.yy.c -o scanner

./scanner tests/test3_identifiers.cm > /dev/null && cat result.txt

# all tests, one after the other
for f in test1.cm tests/*.cm; do echo "== $f"; ./scanner $f > /dev/null && cat result.txt; done
```
