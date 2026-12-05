import 'dart:convert';
import 'dart:io';

import 'token.dart';
import 'scanner.dart';
import 'parser.dart';
import 'ast_nodes.dart';
import 'ast_printer.dart';
import 'evaluator.dart';
import 'runtime_errors.dart';


Never fail_parser(String message) {
    stderr.writeln('lab2: $message');
    exit(65);
}

Never fail_scanner(String message) {
  stderr.writeln('lab1: $message');
  exit(65);
}

Never fail(String message) {
  stderr.writeln('lab0: $message');
  exit(65);
}


void main(List<String> arguments) {
  if (arguments.isEmpty) {
    runrepl();
    return;
  }

  final path = arguments.last;
  final command = arguments.first;

  if (command == '--tokenize') {
    try {
      final source = File(path).readAsStringSync(encoding: utf8);
      run(source, false);
    } on FileSystemException catch (error) {
      fail("cannot read '$path': ${error.message}");
    }
  } else if (command == '--parse') {
    try {
      final source = File(path).readAsStringSync(encoding: utf8);
      run(source, false, parse: true);
    } on FileSystemException catch (error) {
      fail("cannot read '$path': ${error.message}");
    }
  } else if (command == '--eval') {
    try {
      final source = File(path).readAsStringSync(encoding: utf8);
      run(source, false, eval: true);
    } on FileSystemException catch (error) {
      fail("cannot read '$path': ${error.message}");
    }
  } else {
    try {
      final source = File(path).readAsStringSync(encoding: utf8);
      run(source, false, execute: true);
    } on FileSystemException catch (error) {
      fail("cannot read '$path': ${error.message}");
    }
  }
  exit(0);
}

// running the REPL
void runrepl() {
    
    for(;;) {
        stdout.write('> ');
        final line = stdin.readLineSync(encoding: utf8);

        if (line == null || line.trim() == ".exitrepl") {
            stdout.writeln();
            break; // EOF
        }

        if (line.trim().isEmpty) continue;

        run(line, true, execute: true);        
    }
}

void run(String source, bool replMode, {bool parse = false, eval = false, execute = false}) {
    try {
        final scanner = Scanner(source);
        scanner.scanTokens();
        if (!parse && !eval && !execute) {
            for (final token in scanner.tokens) {  
                // prints tokens except EOF when error
                if (scanner.errorFlag && token.type == TokenType.termFile) break;
                stdout.writeln(token.toString()); 
            }
        }
        if (scanner.errorFlag) {
            const errorNames = {
                1: 'Unrecognized character(s)',
                2: 'Unterminated string(s)',
                3: 'Invalid number(s)',
                4: 'Unterminated block comment(s)',
            };
            for (final error in scanner.errorLines) {
                if (replMode) stderr.writeln('lab1: [line ${error.$2}] ${errorNames[error.$1]}: ${error.$3.trimRight()}');
                if (!replMode) fail_scanner('[line ${error.$2}] ${errorNames[error.$1]}: ${error.$3.trimRight()}');   
            }
            
            // do not parse the failed tokenization
            return;
        }  

        if (parse || eval || execute) {
            final parser = Parser(scanner.tokens);
            final program = parser.parse();

            if (parser.errors.isNotEmpty) {
                for (final error in parser.errors) {
                    if (replMode) stderr.writeln('lab2: $error');
                    if (!replMode) fail_parser('$error');   
                }
          
                // do not evaluate failed parsing
                return;

            } 

            if (eval || execute) {
                final evaluator = Evaluator();
                try {
                  for (final source in program.declarations) {
                    if (source is ExprStatement) {
                      stdout.writeln(evaluator.stringify(evaluator.evaluate(source.expression)));
                    }
                    if (execute) {
                      evaluator.execute(source);
                    }
                  }
                } on RuntimeError catch (e) {
                  stderr.writeln('[line ${e.token.line}] Runtime error: ${e.message}');
                  if (!replMode) exit(70);
                }
            } 
            
            else if(program.declarations.isNotEmpty) {
              stdout.writeln(ASTPrinter().print(program));
            }
        }

    } catch (error) {
        stderr.writeln('internal error: $error');
        if (!replMode) exit(70);
    }
}
