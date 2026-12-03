# FiloTik

## Creators

- John Benedict B. Aparicio ([erratic-behaviour])
- Angel Mae T. Carreon ([amcarreon])


## Overview

FiloTiknology (FiloTik) Language is a programming language designed specifically for Filipino netizens, and is inspired by Filipino online slang and TikTok humor vocal stims. The syntax is similar with Java and C, but has the readability of Python. This language aims to make programming understandable and fun despite having minimal technical knowledge. As long as you have spent time scrolling down the internet, you can code. “Kaka-cellphone mo’yan” finally pays off. No to doomscrolling, yes to code & scrolling.

## Host language and build

- Host language: Dart SDK version: 3.13.2
- Version metadata: pubspec.yaml
- Build: `./build.sh`
- [Anything a fresh clone needs to know.]

## Running it


| Command | What it does |
|---|---|
| `./run <file>` | Executes a program. Available from Lab 4. |
| `./run --tokenize <file>` | Prints the token stream. |
| `./run --parse <file>` | Prints the parsed tree. |
| `./run --eval <file>` | Evaluates each expression and prints its value.|
| `./run` | Starts the REPL. |


Exit codes: 0 when the file was accepted, 65 when the scanner or parser rejected it, 70 when the interpreter died partway through.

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
| Parentheses (()) | grouping | - | none | 11 |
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
| Equals (=) | assignment | binary | right | 1 |



### Literals


| Kind | Syntax | Produces |
|---|---|---|
| number | 42 (int), 3.14 (float) | [what runtime value] |
| string | "Uy, Philippines!" | [what runtime value] |
| boolean | omsim = true, nonsince = false | [what runtime value] |
| null/None | waley | [what runtime value] |


### Identifiers

- Start characters: small or capital letters from A to Z
- Continue characters: can contain numbers, letters, underscore (_)
- Case-sensitive: yes
- Cannot contain reserved keywords and whitespaces
- Cannot contain special characters (&, $, #, @, etc.), except underscore (_)

### Comments

- Line comments: `SKL; This is a line comment.`
- Block comments: `SKL: This is a block comment. :IYKYK` (an unclosed block comment is a lexical error)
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
```

| Fields | What does it mean? |
|---|---|
| `Token()` | each tokens scanned |
| `type` | token types |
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

[What runtime values exist, and how they are represented in the host
language.]

### Value printing

- Numbers: a trailing `.0` is dropped, so `5.0` prints as `5` and `2.5` stays `2.5`
- Nil: `waley`
- Booleans: `omsim` and `nonsince`
- Strings: without quotes

### Truthiness

`waley` and `nonsince` are falsey. Everything else is truthy, including `0` and `""`.

### Operator semantics

- Arithmetic: number value [operator] number value, `2 + 3`
- `+` on strings: concatenation, `"Uy!" + "Philippines" = "Uy!Philippines"`
- Mixed types: If the operands have different types, such as number and word, it will return an error. `"depende kung" + 3`
- Comparison: number value [operator] number value, `2 < 3`
- Equality across types: Equality in numbers evaluates whether they are the same value. 
- Division by zero: runtime error
- Indexing: strings only, and positions start at 0: `"abc"[0]` gives `a`. An index that is not a whole number, is negative, or is past the end is a runtime error.

### Scope and bindings

- Redeclaration in the same scope: [allowed or an error]
- Uninitialized variable holds: [value]
- Shadowing: [behavior]
- Undefined name: [static error with exit 65, or runtime error with exit 70]

### Control flow and functions

- Logical operators return: booleans
- Dangling else binds to: cannot occur, `pwidi`, `piro`, and `dipindi` bodies must be blocks (`{ }`)
- Closure capture of a loop variable: [per iteration, or shared]
- Function with no return statement produces: [value]
- Arity mismatch: [message and exit code]

## Native functions


| Name | Arguments | Returns | Notes |
|---|---|---|---|
| [name] | [count and types] | [type] | [caveats] |


## Errors and diagnostics

Message format:

```
lab2: [line 1] Error at ';;': Expect expression
[one real runtime error]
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


```
tests/lab0
  tests/lab0/hello.bro

tests/lab1
  tests/lab1/comments
    tests/lab1/comments/block_comment_at_eof_in_scanner.filo
    tests/lab1/comments/line_comment_at_eof_in_scanner.filo
    tests/lab1/comments/unterminated_block_comment_in_scanner.filo
  tests/lab1/declarations
    tests/lab1/declarations/function_declaration_in_scanner.filo
    tests/lab1/declarations/variable_declaration_in_scanner.filo
  tests/lab1/empty
    tests/lab1/empty/empty.filo
  tests/lab1/invalid_characters
    tests/lab1/invalid_characters/invalid_ampersand_in_scanner.filo
    tests/lab1/invalid_characters/invalid_atsign_in_scanner.filo
    tests/lab1/invalid_characters/invalid_backtick_in_scanner.filo
    tests/lab1/invalid_characters/invalid_colon_in_scanner.filo
    tests/lab1/invalid_characters/invalid_dollar_in_scanner.filo
    tests/lab1/invalid_characters/invalid_numsign_in_scanner.filo
    tests/lab1/invalid_characters/invalid_questionmark_in_scanner.filo
    tests/lab1/invalid_characters/invalid_semicolon_in_scanner.filo
    tests/lab1/invalid_characters/invalid_tilde_in_scanner.filo
    tests/lab1/invalid_characters/invalid_verbar_in_scanner.filo
  tests/lab1/keywords
    tests/lab1/keywords/conditional_keyword_in_scanner.filo
    tests/lab1/keywords/func_keyword_in_scanner.filo
    tests/lab1/keywords/identifier_before_terminator_in_scanner.filo
    tests/lab1/keywords/identifier_in_scanner.filo
    tests/lab1/keywords/logical_keyword_in_scanner.filo
    tests/lab1/keywords/loops_keyword_in_scanner.filo
    tests/lab1/keywords/null_keyword_in_scanner.filo
    tests/lab1/keywords/vardecl_keyword_in_scanner.filo
  tests/lab1/multi_line_inputs
    tests/lab1/multi_line_inputs/multi_line_in_scanner.filo
  tests/lab1/numbers
    tests/lab1/numbers/float_followed_by_char_in_scanner.filo
    tests/lab1/numbers/float_in_scanner.filo
    tests/lab1/numbers/integer_followed_by_char_in_scanner.filo
    tests/lab1/numbers/integer_in_scanner.filo
    tests/lab1/numbers/invalid_numbers_in_scanner.filo
    tests/lab1/numbers/numbers.filo
  tests/lab1/operators
    tests/lab1/operators/arithmetic
      tests/lab1/operators/arithmetic/add_operator_in_scanner.filo
      tests/lab1/operators/arithmetic/div_operator_in_scanner.filo
      tests/lab1/operators/arithmetic/exponent_operator_in_scanner.filo
      tests/lab1/operators/arithmetic/modulo_operator_in_scanner.filo
      tests/lab1/operators/arithmetic/mult_operator_in_scanner.filo
      tests/lab1/operators/arithmetic/sub_operator_in_scanner.filo
    tests/lab1/operators/assignment
      tests/lab1/operators/assignment/equals_operator_in_scanner.filo
      tests/lab1/operators/assignment/not_equals_operator_in_scanner.filo
    tests/lab1/operators/block_delimiters
      tests/lab1/operators/block_delimiters/curlyL_operator_in_scanner.filo
      tests/lab1/operators/block_delimiters/curlyR_operator_in_scanner.filo
    tests/lab1/operators/grouping_delimiters
      tests/lab1/operators/grouping_delimiters/parenL_operator_in_scanner.filo
      tests/lab1/operators/grouping_delimiters/parenR_operator_in_scanner.filo
    tests/lab1/operators/literal_delimiters
      tests/lab1/operators/literal_delimiters/bracketL_operator_in_scanner.filo
      tests/lab1/operators/literal_delimiters/bracketR_operator_in_scanner.filo
    tests/lab1/operators/relational
      tests/lab1/operators/relational/equalEqual_in_scanner.filo
      tests/lab1/operators/relational/greaterEqual_in_scanner.filo
      tests/lab1/operators/relational/greater_in_scanner.filo
      tests/lab1/operators/relational/lessEqual_in_scanner.filo
      tests/lab1/operators/relational/less_in_scanner.filo
      tests/lab1/operators/relational/notEqual_in_scanner.filo
    tests/lab1/operators/all_operators.filo
  tests/lab1/strings
    tests/lab1/strings/escapes.filo
    tests/lab1/strings/multi_line_string.filo
    tests/lab1/strings/unterminated.filo

tests/lab2
  tests/lab2/associativity
    tests/lab2/associativity/arithmetic_assoc_in_parser.filo
    tests/lab2/associativity/comparison_assoc_in_parser.filo
    tests/lab2/associativity/logical_assoc_in_parser.filo
  tests/lab2/comments
    tests/lab2/comments/block_comment_at_eof_in_parser.filo
    tests/lab2/comments/line_comment_at_eof_in_parser.filo
  tests/lab2/empty
    tests/lab2/empty/empty.filo
  tests/lab2/groupings
    tests/lab2/groupings/add_groupings_in_parser.filo
    tests/lab2/groupings/arithmetic_groupings_in_parser.filo
    tests/lab2/groupings/div_groupings_in_parser.filo
    tests/lab2/groupings/mul_groupings_in_parser.filo
    tests/lab2/groupings/sub_groupings_in_parser.filo
  tests/lab2/indexing
    tests/lab2/indexing/indexing_in_parser.filo
  tests/lab2/literals
    tests/lab2/literals/bool_in_parser.filo
    tests/lab2/literals/float_in_parser.filo
    tests/lab2/literals/int_in_parser.filo
    tests/lab2/literals/nil_in_parser.filo
    tests/lab2/literals/string_escapes_in_parser.filo
    tests/lab2/literals/string_in_parser.filo
  tests/lab2/precedence
    tests/lab2/precedence/logical_precedence_in_parser.filo
    tests/lab2/precedence/long_mixed_ops_in_parser.filo
    tests/lab2/precedence/precedence_in_parser.filo
  tests/lab2/rejections
    tests/lab2/rejections/block_recovery_in_parser.filo
    tests/lab2/rejections/closing_parenthesis_in_parser.filo
    tests/lab2/rejections/conditional_no_braces_in_parser.filo
    tests/lab2/rejections/empty_assignment_in_parser.filo
    tests/lab2/rejections/empty_index_in_parser.filo
    tests/lab2/rejections/empty_left_operand_assignment.filo
    tests/lab2/rejections/invalid_binary_in_parser.filo
    tests/lab2/rejections/logical_binary_no_left_in_parser.filo
    tests/lab2/rejections/logical_binary_no_right_in_parser.filo
    tests/lab2/rejections/minus_no_operand_in_parser.filo
    tests/lab2/rejections/not_no_operand_in_parser.filo
    tests/lab2/rejections/symbol_not_in_parser.filo
    tests/lab2/rejections/unbalanced_in_parser.filo
    tests/lab2/rejections/unclosed_index_in_parser.filo
    tests/lab2/rejections/unclosed_parenthesis_in_parser.filo
  tests/lab2/statements
    tests/lab2/statements/conditional_in_parser.filo
    tests/lab2/statements/for_loop_in_parser.filo
    tests/lab2/statements/print_in_parser.filo
  tests/lab2/unary
    tests/lab2/unary/chained_unary_in_parser.filo
    tests/lab2/unary/minus_operator_in_parser.filo
    tests/lab2/unary/negative_number_in_parser.filo
    tests/lab2/unary/not_operator_in_parser.filo
  tests/lab2/test.filo
```

Run locally with:

```bash
curl -sSL https://raw.githubusercontent.com/WhiteLicorice/cmsc-124-harness/v1.1/run_tests.py -o run_tests.py
./build.sh
python3 run_tests.py tests/lab0
python3 run_tests.py tests/lab1
python3 run_tests.py tests/lab2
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

- [What doesn't work, what is unimplemented, where behavior is worse than you
  would like.]

## Changelog


| Activity | What changed in the language |
|---|---|
| Lab 1 | added scanner |
| Lab 2 | added grammar, added parser, added ast printer |
| Lab 3 | added unary negation (`-x`, `-(4 + 5)`) |
