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
- __Logical Operators__: short-circuits when - Logical OR `o` is `omsim` if left side is already true; Logical AND `at` is `nonsince` if left side is already false. The result is always `omsim` or `nonsince`, never an operand, so `waley o "hello"` is `omsim`.
- __Division by zero__: runtime error for both `/` and `%`
- __Remainder__: `%` never returns a negative number, so `-7 % 3` is `2`
- __Evaluation order__: left to right. In `a + b`, `a` is evaluated before `b`. `o` and `at` evaluate their right side only when the left side does not decide the answer.
- __Calls__: `yoohoo f(a, b)` looks up `f`, evaluates the arguments left to right, then calls it. `f` must be a name, so `yoohoo f()()` is not valid syntax; store the result first (`ang g = yoohoo f();; yoohoo g();;`). Calling a value that is not a function is a runtime error: `Can only call functions.`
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
| Block-local (`ang` in `{ }`) | after its `ang` runs, to the closing `}` | when its `ang` runs | when the block exits, unless a function declared inside still refers to it | yes / yes |
| Parameter | inside the function body | when the call starts | when the call returns, unless a function declared inside still refers to it | yes / yes |
| Function (`avisala`) | after its `avisala` runs | when its `avisala` runs | like any other binding in that scope | yes / yes |
| Native (`dugtong`, `meany`, `tuodbala`) | the whole program | before the first line runs | end of the program | yes / yes |

- Binding time: name-to-storage and name-to-value are both bound at runtime, when the `ang` statement executes. The type is bound with each value, so it changes on assignment.
- Storage categories: globals behave like static storage, alive for the whole run. Block locals and parameters are stack-dynamic: a block or call gets a fresh environment on entry and drops it on exit. A closure is the exception: a function keeps the environment it was declared in, so that environment lives on (implicit heap-dynamic) for as long as the function value is reachable. Dart's garbage collector reclaims it after that.
- Scope vs lifetime: leaving a block hides its names and ends their storage. When a runtime error escapes a block, the interpreter still restores the outer environment (a `finally`), so the REPL keeps working in global scope.

### Output

- `./run <file>`: only `imnida` prints. Bare expressions like `1 + 2;;` are evaluated and discarded.
- `./run` (REPL) and `./run --eval <file>`: a bare expression statement also prints its value.

### Control flow and functions

- Logical operators return: booleans (`omsim` or `nonsince`). Short-circuits logical OR `o` when the left side is already true, and the logical AND `at` when the left side is already false.
- Dangling else binds to: cannot occur, `pwidi`, `piro`, and `dipindi` bodies must be blocks (`{ }`)
- Conditions are checked top to bottom and only the first truthy branch runs; the conditions after it are never evaluated. With no matching branch and no `dipindi`, nothing runs and the program goes on to the next statement (`tests/lab5/conditional_branches.filo`).
- Closure capture of a loop variable: shared. The initializer variable is in one scope for the whole for-loop, closures get the latest value of the variable every increment. For variables declared inside the loop body, it is new every iteration since the block of the loop body has a new scope at each iteration.
- Loops: `whiletch` checks its condition before each pass, so a false condition runs the body zero times. `forda` is run directly, not desugared into `whiletch`, so `oops` (continue) still runs the increment. Its initializer lives in the loop's own scope and is gone after the loop.
- `aynakatulog` and `oops` stop or skip only the innermost loop. They are legal only inside a loop body, and a function declared inside a loop does not count as inside it. Using them anywhere else is a syntax error found before running: `Can't use 'aynakatulog' outside a loop` (exit 65).
- Functions are values. `avisala` binds the function to its name in the current scope, and the name can be passed as an argument, returned, stored with `ang`, or printed (`<fn name>`, `<native fn dugtong>`).
- Calls: each call gets a fresh environment whose parent is the environment where the function was declared (lexical scope), not the caller's. Parameters are defined there, so they are local to that call.
- Function results: `ohsimon value;;` leaves the function at once, even from inside nested loops and `pwidi`s, and gives `value`. A bare `ohsimon;;` gives `waley`.
- Function with no return statement produces: `waley`
- `ohsimon` is legal only inside a function body. At top level it is a syntax error: `Can't use 'ohsimon' outside a function` (exit 65).
- Closure capture: escaping closures are supported. A function returned from another function keeps the variables of the call that made it, and each call makes new ones, so two counters from one factory count separately (`tests/lab5/closure_counter.filo`).
- Recursion and mutual recursion: a function can call itself or a function declared after it, since names are looked up when the call runs. Calls can nest 1000 deep; one more is a runtime error, `Stack overflow.`, instead of crashing the interpreter.
- Arity mismatch throws runtime error that exit 70 with message: `[line #] Runtime error: Expected <number of callee arity> arguments but got <number of callee args>.`

## Native functions

All three are defined in the global scope before the program runs, so a script can shadow them with its own `ang` or `avisala` of the same name. `dugtong` and `meany` take any number of arguments, so the arity check is skipped for them and each checks its own arguments instead. `tuodbala` takes none, and the usual arity check applies.

| Name | Arguments | Returns | Notes |
|---|---|---|---|
| `dugtong` | any number, all numbers | number | the sum of the arguments; `yoohoo dugtong()` is `0`. A non-number argument is a runtime error: `dugtong only takes numbers.` |
| `meany` | one or more, all numbers | number | the average of the arguments, so `yoohoo meany(1, 2)` is `1.5`. No arguments is a runtime error: `meany needs at least 1 argument.` A non-number is `meany only takes numbers.` |
| `tuodbala` | none | boolean | a coin flip: `omsim` or `nonsince` at random, different on each call and each run. Passing an argument is a runtime error: `Expected 0 arguments but got 1.` |


## Errors and diagnostics

Message format: 
- For lab 1 (tokenization) and 2 (parsing): `lab*: [line #] [error message]` and exit 65
- For lab 3 to 5 (evaluator & interpreter): `[line #] Runtime error: [error message]` and exit 70

```
lab1: [line 1] Unrecognized character(s): @
lab2: [line 1] Error at ';;': Expect expression
lab2: [line 3] Error at 'ohsimon': Can't use 'ohsimon' outside a function
[line 1] Runtime error: Cannot divide the number by 0.
[line 2] Runtime error: Expected 2 arguments but got 1.
[line 2] Runtime error: Can only call functions.
[line 1] Runtime error: Stack overflow.
[line 1] Runtime error: dugtong only takes numbers.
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

- Every `tests/lab*` folder has a `manifest.json` with `.filo` in its `ext` field.
- Lab 1 and lab 2 use sidecar mode: each `.filo` test has a matching `.expected` file (and a `.exit` file when it should fail).
- Lab 3 to lab 5 use inline mode: the expected output sits in the test file itself as `SKL; expect: <value>` comments, one per printed line, in order.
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
python3 run_tests.py tests/lab5
```

## Sample code

The example programs live in `examples/`. Build once with `./build.sh`, then run any of them with `./run`:

| Program | What it shows | Run it with |
|---|---|---|
| `grade_report.filo` | averages quiz scores with `meany`, curves them with a function made by another function, and picks a letter grade with `pwidi`/`piro`/`dipindi` | `./run examples/grade_report.filo` |
| `tindahan_simulation.filo` | a week at a sari-sari store: a `forda` over seven days, a closure that makes repeatable random demand, and restocking when stock runs low | `./run examples/tindahan_simulation.filo` |
| `bill_split_assignment.filo` | assignment reaching an outer variable from inside blocks (Lab 4) | `./run examples/bill_split_assignment.filo` |
| `senior_discount_shadowing.filo` | an inner `ang` shadowing an outer one (Lab 4) | `./run examples/senior_discount_shadowing.filo` |

A short program, from `examples/grade_report.filo`:

```
avisala letter(score) {
    pwidi (score >= 90) { ohsimon "A";; }
    piro (score >= 80) { ohsimon "B";; }
    piro (score >= 70) { ohsimon "C";; }
    piro (score >= 60) { ohsimon "D";; }
    dipindi { ohsimon "F";; }
}

avisala makeCurve(bonus) {
    avisala curve(score) {
        ang curved = score + bonus;;
        pwidi (curved > 100) { ohsimon 100;; }
        ohsimon curved;;
    }
    ohsimon curve;;
}

ang plusFive = yoohoo makeCurve(5);;
ang final = yoohoo plusFive(yoohoo meany(85, 90, 95));;
imnida(final);;
imnida(yoohoo letter(final));;
```

Output:

```
95
A
```

## Design rationale

- __Slang keywords__: every keyword is Filipino online slang (`ang`, `pwidi`, `yoohoo`, `ohsimon`), so the language reads like a chat thread. The cost is that the keywords say nothing to someone outside that culture, so the keyword table above matters.
- __Blocks required after `pwidi`, `piro`, `dipindi`__: forcing `{ }` means the dangling-else problem cannot happen, and `piro` gives else-if without nesting.
- __`forda` is not desugared__: desugaring into `whiletch` would make `oops` skip the increment and loop forever, so `forda` keeps its own evaluator case instead.
- __Logical operators return booleans__: `o` and `at` always give `omsim` or `nonsince`. That is easier to explain than returning an operand, but it gives up the `value o default` idiom.
- __Undefined names are caught at runtime__: this keeps mutual recursion working without a separate resolver pass, at the cost of finding a misspelled name only when that line runs.
- __Calls need `yoohoo` and a name__: `yoohoo f(x)` keeps the call visible in the source, but it means a returned function has to be stored before it can be called.
- __Natives take any number of arguments__: `dugtong` and `meany` are variadic (arity `-1`) because summing or averaging a fixed count is not useful. They check their own arguments, and their errors still carry the call's line.
- __What writing the examples showed__: printing a label next to a number takes two `imnida` lines, because `"text" + 1` is an error and there is no number-to-string conversion. With no lists, per-day data in the store simulation has to be folded into running totals as it goes.

## Known limitations

- Whole numbers wrap around past 64 bits instead of raising an error.
- Decimals are binary floating point, so `0.1 + 0.2` prints `0.30000000000000004`.
- Use of REPL only reads one command line. Entering the input means submitting it for the language to evaluate and prints the output. Then, produces the next line for another expression.
- Type casting or explicit type conversion is not yet supported in this language. Integer implicitly converts to float in arithmetic when one operand is a float with a decimal point that is not zero (e.g. `3.1`). 
- No number-to-string conversion, so a number cannot be joined to text with `+`; print the label and the number with separate `imnida` statements.
- No lists or other collections. A program that needs many values has to keep running totals instead.
- A call must name the function (`yoohoo f(x)`), so a call cannot be applied straight to another call's result (`yoohoo f()()`).
- Calls can nest at most 1000 deep. Deeper recursion stops with the runtime error `Stack overflow.` (exit 70), even when the host could go further.
- A closure made in a `forda` loop sees the loop's initializer variable as one shared variable, so every such closure sees its last value (`tests/lab5/loop_capture.filo`).

## Changelog

| Activity | What changed in the language |
|---|---|
| Lab 1 | added scanner |
| Lab 2 | added grammar, added parser, added ast printer |
| Lab 3 | added unary negation (`-x`, `-(4 + 5)`), added operation evaluators, changes in error printing format |
| Lab 4 | added ang declarations, assignment, blocks with lexical scope, imnida output, file and REPL execution |
| Lab 5 | added pwidi/piro/dipindi conditionals, whiletch and forda loops with aynakatulog and oops, avisala functions with ohsimon, closures, recursion with a stack-overflow error, the dugtong, meany, and tuodbala natives, arity checks, and the rule that ohsimon, aynakatulog, and oops are rejected outside a function or loop |
