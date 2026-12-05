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
    // fail('expected one source-file path');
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
      run(source, false, eval:true);
    } on FileSystemException catch (error) {
      fail("cannot read '$path': ${error.message}");
    }
  } else {
    try {
      final source = File(path).readAsStringSync(encoding: utf8);
      stdout.write(source);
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

        run(line, true, eval: true);        
    }
}

void run(String source, bool replMode, {bool parse = false, eval = false}) {
    try {
        final scanner = Scanner(source);
        scanner.scanTokens();
        if (!parse && !eval) {
            for (final token in scanner.tokens) {  
                // prints tokens except EOF when error
                if (scanner.errorFlag && token.type == TokenType.termFile) break;
                stdout.writeln(token.toString()); 
            }
        }
        if (scanner.errorFlag) {
            const errorNames = {
                1: 'unrecognized character(s)',
                2: 'unterminated string(s)',
                3: 'invalid number(s)',
                4: 'unterminated block comment(s)',
            };
            for (final error in scanner.errorLines) {
                if (replMode) stderr.writeln('lab1: ${errorNames[error.$1]} at line ${error.$2}: ${error.$3.trimRight()}');
                if (!replMode) fail_scanner('${errorNames[error.$1]} at line ${error.$2}: ${error.$3.trimRight()}');   
            }
            // do not parse the failed tokenization
            return;
        }  

        if (parse || eval) {
            final parser = Parser(scanner.tokens);
            final program = parser.parse();

            if (parser.errors.isNotEmpty) {
                for (final error in parser.errors) {
                    // stderr.writeln('lab2: $error');
                    if (replMode) stderr.writeln('lab2: $error');
                    if (!replMode) fail_parser('$error');   
                }
                //if (!replMode) fail_parser('parsing failed.');
                // do not evaluate failed parsing
                return;

            } 

            if (eval) {
                final evaluator = Evaluator();
                try {
                  for (final source in program.declarations) {
                    if (source is ExprStatement) {
                      stdout.writeln(evaluator.stringify(evaluator.evaluate(source.expression)));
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
