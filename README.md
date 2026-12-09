# FiloTik

## Creators

- John Benedict B. Aparicio ([erratic-behaviour])
- Angel Mae T. Carreon ([amcarreon])


## Overview

FiloTiknology (FiloTik) Language is a programming language designed specifically for Filipino netizens, and is inspired by Filipino online slang and TikTok humor vocal stims. The syntax is similar with Java and C, but has the readability of Python. This language aims to make programming understandable and fun despite having minimal technical knowledge. As long as you have spent time scrolling down the internet, you can code. “Kaka-cellphone mo ’yan” finally pays off. No to doomscrolling, yes to code & scrolling.

## Host language and build

- Host language: Dart SDK version: 3.13.2
- Version metadata: pubspec.yaml
- Build: `./build.sh` resolves dependencies and interpreter. Run again for updated changes in the language.

## Running it

| Command | What it does |
|---|---|
| `./run <file>` | Executes a program. Available from Lab 4. |
| `./run --tokenize <file>` | Prints the token stream. |
| `./run --parse <file>` | Prints the parsed tree. |
| `./run --eval <file>` | Runs the file and also prints the value of each bare expression statement. |
| `./run` | Starts the REPL for quick printing of expression and values. It runs the command line and evaluates after clicking enter. It keeps in session even after error, and reports error. REPL exits at `.exitrepl` or `Ctrl + C` key. |

### Exit Codes
- `0` : when the file was accepted; successful.
- `65`: when the scanner or parser rejected it.
- `70`: when the interpreter died partway through.


## File extension

`.filo`

## Lexical structure

### Keywords

| Keyword | Purpose |
|---|---|
| ang| Var declaration|
| avisala | Function declaration |
| yoohoo | Function call |
| ohsimon | Returning a value from a function |
| omsim | Boolean value: True |
| nonsince | Boolean value: False |
| pwidi, piro, dipindi | Conditional statements: if, else if, and else |
| forda | For loops |
| whiletch | While loops |
| oops | Continue loop |
| aynakatulog | Break loop |
| imnida | Print statement |
| sabihinmona | User input |
| waley | nil value |
| o | Logical OR |
| at | Logical AND |
| mama_mo | Logical NOT |


### Operators
Precedence: 1=loosest

| Operator | Category | Operands | Associativity | Precedence |
|---|---|---|---|---|
| Parentheses (()) | grouping | - | none | 11 (tightest) |
| Index ([]) | indexing | postfix | left | 10 |
| Logical NOT (mama_mo) | logical | unary | right | 9 |
| Negation (-) | arithmetic | unary | right | 9 |
| Exponent (^) | arithmetic | binary | right | 8 |
| Multiply (*), Divide (/), Modulo (%) | arithmetic | binary | left | 7 |
| Add (+), Subtract (-) | arithmetic | binary | left | 6 |
| Less than (<), Less than or equal (<=), More than (>), More than or equal (>=) | comparison | binary | left | 5 |
| Equality (==), Inequality (!=) | comparison | binary | left | 4 |
| Logical AND (at) | logical | binary | left | 3 |
| Logical OR (o) | logical | binary | left | 2 |
| Equals (=) | assignment | binary | right | 1 (loosest) |

### Literals

| Kind | Syntax | Produces |
|---|---|---|
| number | 42 (int), 3.14 (float) | int, float |
| string | "Uy, Philippines!"; escapes `\n` for newline | string |
| boolean | omsim = true, nonsince = false | bool |
| null/None | waley | null |


### Identifiers

- Start characters: small or capital letters from A to Z
- Continue characters: can contain numbers, letters, underscore (_)
- Case-sensitive: yes
- Cannot contain reserved keywords and whitespaces
- Cannot contain special characters (&, $, #, @, etc.), except underscore (_)

### Comments

- Line comments: `SKL; This is a line comment.`
- Block comments: `SKL: This is a block comment. :IYKYK` (an unclosed block comment is a lexical error (exit 65))
- Nesting: not supported
- Harness note: lab 1 and lab 2 use sidecar mode, so no comment_prefix is set in their manifests.

## Whitespace and termination

- Whitespace significant: no
- Statement terminator: ;;
- Block delimiters: curly braces
- Grouping delimiters: parentheses

## Token output format

```
Token(type:TokenType.number_float, lexeme:3.14, literal:3.14, line:1)

Token(type:TokenType.string, lexeme:"next is string", literal:next is string, line:2)

Token(type:TokenType.termFile, lexeme:, literal:null, line:3)
```

| Fields | What does it mean? |
|---|---|
| `Token()` | each tokens scanned |
| `type` | token types; termFile is EOF |
| `lexeme` | the actual sequence of characters |
| `literal` | the actual value read by the program |
| `line` | where the token resides |

## Grammar

```
program       → declaration* EOF

declaration   → var_decl | func_decl | statement
var_decl      → "ang" IDENTIFIER "=" expression ";;"
func_decl     → "avisala" IDENTIFIER "(" parameters? ")" block
parameters    → IDENTIFIER ( "," IDENTIFIER )*

statement     → expr_stmt
                | print_stmt 
                | cond_stmt 
                | while_stmt 
                | for_stmt
                | return_stmt
                | break_stmt
                | continue_stmt
                | block
expr_stmt     → expression ";;"
print_stmt    → "imnida" expression ";;"
cond_stmt     → "pwidi" "(" expression ")" block
                ( "piro" "(" expression ")" block )*
                ( "dipindi" block )?
while_stmt    → "whiletch" "(" expression ")" statement
for_stmt      → "forda" "(" ( var_decl | expr_stmt | ";;" )
                 expression? ";;" expression? ")" statement
return_stmt   → "ohsimon" expression? ";;"
break_stmt    → "aynakatulog" ";;"
continue_stmt → "oops" ";;"
block         → "{" declaration* "}"

expression    → assignment
assignment    → IDENTIFIER "=" assignment | logicalOR
logicalOR     → logicalAND ( "o" logicalAND )*
logicalAND    → equality ( "at" equality )*
equality      → comparison ( ( "!=" | "==" ) comparison )*
comparison    → term ( ( ">" | ">=" | "<" | "<=" ) term )*
term          → factor ( ( "-" | "+" ) factor )*
factor        → exponent ( ( "/" | "*" | "%" ) exponent )*
exponent      → unary "^" exponent | unary
unary         → ( "mama_mo" | "-" ) unary | index
index         → primary ( "[" expression "]" )*
primary       → NUMBER_FLOAT | NUMBER_INT | STRING | IDENTIFIER | "omsim" | "nonsince" | "waley"
                | func_call | input | "(" expression ")"
func_call     → "yoohoo" IDENTIFIER "(" arguments? ")"
arguments     → expression ( "," expression )*
input         → "sabihinmona" "(" expression? ")"
```

## Parse output format

```
(+ 1 (* 2 3))
```
- Groupings print as: `(grp (+ 4 5))` 
- Indexing prints as: `(index a 0)`
- Numbers print as: int `4` and float `4.0`
- Negation prints as: `(- x)`. Negative numbers are negations too, so `-4` prints as `(- 4)` and `--4` prints as `(- (- 4))`
- Strings print in double quotes, with `\"`, `\\`, and line breaks (`\n`, `\r`) escaped. A Windows line break inside a string is read as `\n`
- File splitting: an expression ends at `;;`, a block at `}`. `--parse` prints one line per top-level declaration or statement.
- An empty or comment-only file is valid: it prints nothing and exits 0

## Semantics

### Values and types

Every FiloTik value is stored as a Dart `Object?`, and the evaluator asks it what it is with `is` checks (`value is num`, `value is String`).

| FiloTik value | Dart value | Example |
|---|---|---|
| number | `num`: `int` for whole literals, `double` for decimal literals | `42`, `3.14` |
| string | `String` | `"Uy!"` |
| boolean | `bool` | `omsim` is `true`, `nonsince` is `false` |
| nil | `null` | `waley` |

Why `Object?`: Dart already gives one type that holds anything, with `?` admitting `null`, so it covers all four kinds without extra code. Every Dart object knows its own runtime type, so `is` works as the type tag, and numbers need no conversion because they are Dart numbers already. A wrapper class per value type was the alternative, but it would only repeat the tag Dart already keeps.

- Whole numbers stay `int` and decimals stay `double`. Mixing them gives a `double`, and `/` always gives a `double` (`6 / 2` is `3.0`, printed as `3`).
- Whole numbers are 64-bit and wrap around: `9223372036854775807 + 1` is `-9223372036854775808`.
- `^` always computes with decimals, so `2 ^ 64` is `18446744073709552000` instead of wrapping.

### Value printing

- __Numbers__: a trailing `.0` is dropped, so `5.0` prints as `5` and `2.5` stays `2.5`
- __Nil__: `waley`
- __Booleans__: `omsim` and `nonsince`
- __Strings__: without quotes
- __NaN or Infinity__: runtime error

### Truthiness

`waley` and `nonsince` are falsey. Everything else is truthy, including `0` and `""`.

### Operator semantics

- __Arithmetic__: number value [operator] number value, `2 + 3`
- __`+` on strings__: concatenation, `"Uy!" + "Philippines" = "Uy!Philippines"`
- __Mixed types__: If the operands have different types, such as number and word, it will throw a runtime error. `"depende kung" + 3` throws runtime error: Operands must be two numbers or two strings.
- __Comparison__: number value [operator] number value, `2 < 3`
- __Equality across types__: Equality in numbers evaluates whether they are the same value. `2 == 2.0` is `omsim` `2 == "two"` is `nonsince`.
- __Logical Operators__: short-circuits when - Logical OR `o` is `omsim` if left side is already true; Logical AND `at` is `nonsince` if left side is already false.
- __Division by zero__: runtime error for both `/` and `%`
- __Remainder__: `%` never returns a negative number, so `-7 % 3` is `2`
- __Evaluation order__: left to right. In `a + b`, `a` is evaluated before `b`. `o` and `at` evaluate their right side only when the left side does not decide the answer.
- __Calls__: functions arrive in Lab 5, so `yoohoo f()` is a runtime error for now: `Undefined variable 'f'.`
- __Indexing__: strings only, and positions start at 0: `"abc"[0]` gives `a`. An index that is not a whole number, is negative, or is past the end is a runtime error.

### Paradigm and mutability

- Paradigm: imperative. A program is a list of declarations and statements run top to bottom.
- Mutability: bindings are mutable. `ang` creates a binding and `=` updates one that already exists.
- Typing: dynamic. A binding has no fixed type, so `x = "hi";;` is legal after `ang x = 1;;`.

### Scope and bindings

- Scope rule: lexical (static). Each block's environment points to the environment of the block that encloses it in the source, and lookup follows that chain outward.
- Where bindings appear: `ang` always defines in the current block's environment, never searching outward.
- Which binding wins: the innermost one. Lookup stops at the first environment that holds the name, so an inner `ang x` shadows the outer `x` until its block ends, and the outer `x` is untouched.
- Assignment: `=` never creates a binding. It searches outward for an existing one and updates it, so assigning inside a block can change an outer variable. Assignment is an expression and gives the assigned value: `ang r = (x = 15);;` sets both to `15`.
- Initializer: evaluated before the name is defined, so `ang x = x + 10;;` inside a block reads the outer `x`.
- Redeclaration in the same scope: allowed, it replaces the old value (`ang x = 1;; ang x = 2;;`).
- Uninitialized variables: not allowed. `ang x;;` is a syntax error (exit 65).
- Undefined name: reading or assigning a name with no binding is a runtime error, `Undefined variable 'x'.` (exit 70). It is checked at runtime, not before, so Lab 5 functions can call each other in any order.

### Binding time and storage lifetime

| Binding | Visible from | Storage begins | Storage ends | Value / type can change |
|---|---|---|---|---|
| Global (`ang` at top level) | after its `ang` runs | when its `ang` runs | end of the program (or REPL session) | yes / yes |
| Block-local (`ang` in `{ }`) | after its `ang` runs, to the closing `}` | when its `ang` runs | when the block exits | yes / yes |

- Binding time: name-to-storage and name-to-value are both bound at runtime, when the `ang` statement executes. The type is bound with each value, so it changes on assignment.
- Storage categories: globals behave like static storage, alive for the whole run. Block locals are stack-dynamic: a block gets a fresh environment on entry, and it is discarded on exit since nothing can still refer to it yet (no closures until Lab 5).
- Scope vs lifetime: leaving a block hides its names and ends their storage. When a runtime error escapes a block, the interpreter still restores the outer environment (a `finally`), so the REPL keeps working in global scope.

### Output

- `./run <file>`: only `imnida` prints. Bare expressions like `1 + 2;;` are evaluated and discarded.
- `./run` (REPL) and `./run --eval <file>`: a bare expression statement also prints its value.

### Control flow and functions

- Logical operators return: booleans (`omsim` or `nonsince`). Short-circuits logical OR `o` when the left side is already true, and the logical AND `at` when the left side is already false.
- Dangling else binds to: cannot occur, `pwidi`, `piro`, and `dipindi` bodies must be blocks (`{ }`)
- Closure capture of a loop variable: shared. The initializer variable is in one scope for the whole for-loop, closures get the latest value of the variable every increment. For variables declared inside the loop body, it is new every iteration since the block of the loop body has a new scope at each iteration.
- Function with no return statement produces: `waley`
- Arity mismatch throws runtime error that exit 70 with message: `[line #] Runtime error: Expected <number of callee arity> arguments but got <number of callee args>.`

## Native functions

Both are defined in the global scope before the program runs, so a script can shadow them with its own `ang` or `avisala` of the same name. They take any number of arguments, so the arity check is skipped for them; each checks its own arguments instead.

| Name | Arguments | Returns | Notes |
|---|---|---|---|
| `dugtong` | any number, all numbers | number | the sum of the arguments; `yoohoo dugtong()` is `0`. A non-number argument is a runtime error: `dugtong only takes numbers.` |
| `meany` | one or more, all numbers | number | the average of the arguments, so `yoohoo meany(1, 2)` is `1.5`. No arguments is a runtime error: `meany needs at least 1 argument.` A non-number is `meany only takes numbers.` |


## Errors and diagnostics

Message format: 
- For lab 1 (tokenization) and 2 (parsing): `lab*: [line #] [error message]` and exit 65
- For lab 3 & 4 (evaluator & interpreter): `[line #] Runtime error: [error message]` and exit 70

```
lab1: [line 1] Unrecognized character(s): @
lab2: [line 1] Error at ';;': Expect expression
[line 1] Runtime error: Cannot divide the number by 0.
```

| Failure | Exit code |
|---|---|
| lexical error | 65 |
| syntax error | 65 |
| parser error | 65 |
| runtime error | 70 |

## Testing conventions

| Folder | Activity | Mode | Flag |
|---|---|---|---|
| tests/lab1 | Scanner | sidecar | `--tokenize` |
| tests/lab2 | Parser | sidecar | `--parse` |
| tests/lab3 | Evaluator | inline | `--eval` |
| tests/lab4 | Context | inline | none |
| tests/lab5 | Functions | inline | none |

- `.filo` files extension have corresponding `.expected` files in `tests/lab*/*` folder, each having a `tests/lab*/manifest.json` with `.filo` in `ext` field, except for lab4 that only contains inline comments of expected values (`SKL; expect <value>`) for the evaluated expressions.
- Reading the inline comments for errors and empty values are the following:
  - Runtime errors inline comment: `SKL; expect runtime error: <error message>`
  - Lexical, syntax, or parser errors inline comment: `SKL; expect error: <error message>`
  - No expected value: `SKL; expect nothing`

<br>

__Run locally with:__

```bash
curl -sSL https://raw.githubusercontent.com/WhiteLicorice/cmsc-124-harness/v1.1/run_tests.py -o run_tests.py
./build.sh
python3 run_tests.py tests/lab0
python3 run_tests.py tests/lab1
python3 run_tests.py tests/lab2
python3 run_tests.py tests/lab3
python3 run_tests.py tests/lab4
```

## Sample code

```
[a short program]
```

Output:

```
[its output]
```

## Design rationale

[Why the language is the way it is. Cover the choices that surprised you, the
features you cut, and the decisions you reversed. Specific reasons, not
approval of your own work.]

## Known limitations

- Whole numbers wrap around past 64 bits instead of raising an error.
- Decimals are binary floating point, so `0.1 + 0.2` prints `0.30000000000000004`.
- Use of REPL only reads one command line. Entering the input means submitting it for the language to evaluate and prints the output. Then, produces the next line for another expression.
- Type casting or explicit type conversion is not yet supported in this language. Integer implicitly converts to float in arithmetic when one operand is a float with a decimal point that is not zero (e.g. `3.1`). 

## Changelog

| Activity | What changed in the language |
|---|---|
| Lab 1 | added scanner |
| Lab 2 | added grammar, added parser, added ast printer |
| Lab 3 | added unary negation (`-x`, `-(4 + 5)`), added operation evaluators, changes in error printing format |
| Lab 4 | added ang declarations, assignment, blocks with lexical scope, imnida output, file and REPL execution |
