part of 'evaluator.dart';

// Lab 5 fundamentals: control flow, functions, and native functions.
// a part of evaluator.dart, so it shares the evaluator's private scope (_environment, _isTruthy)
// execute() in evaluator.dart hands each Lab 5 statement to a method here

extension Fundamentals on Evaluator {
    // CONDITIONALS
    // pwidi (if), piro (else if), dipindi (else)
    // conditions are checked top to bottom, and only the first truthy one's block runs;
    // the conditions after it are never evaluated
    // no branch matched and no dipindi: nothing runs, the statement produces nothing
    void _executeCond(CondStatement node) {
        for (final (condition, branch) in node.branches) {
            if (_isTruthy(evaluate(condition))) {
                execute(branch); // a block, so it gets its own scope
                return;
            }
        }

        final elseBranch = node.elseBranch;
        if (elseBranch != null) execute(elseBranch);
    }

    // LOOPS
    // whiletch (while)
    void _executeWhile(WhileStatement node) {
        while (_isTruthy(evaluate(node.condition))) {
          try {
            execute(node.body);
          } on BreakSignal {
            break;
          } on ContinueSignal {
            continue;
          }
        }
    }

    // forda (for), run directly instead of desugared so oops (continue) still runs the increment
    void _executeFor(ForStatement node) {
        final init = node.initializer;
        final condition = node.condition;
        final increment = node.increment;

        // loop gets its own scope
        final prev = _environment;
        _environment = Environment(prev);

        try {
          if (init != null) execute(init);

          while (condition == null || _isTruthy(evaluate(condition!))) {
            try {
              execute(node.body);
            } on BreakSignal {
              break;
            } on ContinueSignal {
              // just fall through
            }
            if (increment != null) evaluate(increment);
          }
        } finally {
          _environment = prev;
        }
        
    }

    // breaks
    void _executeBreak(BreakStatement node) =>
        throw BreakSignal();

    // loop skipping
    void _executeContinue(ContStatement node) =>
        throw ContinueSignal();

    // FUNCTIONS
    // avisala (function declaration), a Callable that keeps its defining environment
    // Binding the name in the same scope the function captured is what lets 
    //it call itself and its neighbours
    void _executeFuncDecl(FuncDeclaration node) =>
        _environment.define(node.name.lexeme, UserFunction(node, _environment));

    // ohsimon (return) evaluates first before signal
    void _executeReturn(RetStatement node) {
      final expr = node.value;
      final value = expr == null ? null : evaluate(expr);
      throw ReturnSignal(value);
    }

    // yoohoo name(args): called from Call case in evaluator
    Object? _evaluateCall(Call node) {
      // finding callee in the environment first
      // so undefined name of callee is a runtime error
      final callee = _environment.get(node.name);
      final arguments = [for (final argument in node.arguments) evaluate(argument)];

      if (callee is! Callable) {
          throw RuntimeError(node.name, "Can only call functions.");
      }
      // arity -1 (variadic natives) skips the count check
      if (callee.arity >= 0 && arguments.length != callee.arity) {
          throw RuntimeError(node.name, "Expected ${callee.arity} arguments but got ${arguments.length}.");
      }

      try {
          return callee.call(this, arguments);
      } on ArgumentError catch (e) {
          throw RuntimeError(node.name, '${e.message}');
      }
    }
}

// NATIVE FUNCTIONS
// written in Dart and defined in the global scope before any user code runs,
// so a script can shadow them with its own ang or avisala of the same name
Environment _globals() => Environment()
    ..define('dugtong', Dugtong())
    ..define('meany', Meany())
    ..define('tuodbala', Tuodbala());

// tuodbala(): a coin flip, omsim or nonsince at random
class Tuodbala implements Callable {
  static final _random = Random();

  @override
  int get arity => 0;

  @override
  Object? call(Evaluator evaluator, List<Object?> args) => _random.nextBool();

  @override
  String toString() => '<native fn tuodbala>';
}

// dugtong(x1, x2, ...): the sum of every argument; dugtong() is 0
class Dugtong implements Callable {
  @override
  int get arity => -1;

  @override
  Object? call(Evaluator evaluator, List<Object?> args) => _sumNumbers('dugtong', args);

  @override
  String toString() => '<native fn dugtong>';
}

// meany(x1, x2, ...): the average of every argument, needs at least one
class Meany implements Callable {
  @override
  int get arity => -1;

  @override
  Object? call(Evaluator evaluator, List<Object?> args) {
      if (args.isEmpty) throw ArgumentError('meany needs at least 1 argument.');
      return _sumNumbers('meany', args) / args.length;
  }

  @override
  String toString() => '<native fn meany>';
}

// shared by both natives so the number check is written once
num _sumNumbers(String name, List<Object?> args) {
  num total = 0;
  for (final arg in args) {
      if (arg is! num) throw ArgumentError('$name only takes numbers.');
      total += arg;
  }
  return total;
}

// control flows
class BreakSignal {}

class ContinueSignal{}
class ReturnSignal {
  final Object? value;
  ReturnSignal(this.value);
}

class UserFunction implements Callable {
  final FuncDeclaration declaration;
  final Environment closure;

  UserFunction(this.declaration, this.closure);
  // guards against runaway recursion so a StackOverflowError never escapes
  static int _depth = 0;
  static const int _maxDepth = 1000;

  @override
  int get arity => declaration.parameters.length;

  @override
  Object? call(Evaluator evaluator, List<Object?> args) {
      if (_depth >= _maxDepth) {
          throw RuntimeError(declaration.name, 'Stack overflow.');
      }

      // fresh scope per call; its parent is the ccaptured scope (the closure)
      final scope = Environment(closure);
      for (var i = 0; i < declaration.parameters.length; i++) {
          scope.define(declaration.parameters[i].lexeme, args[i]);
      }

      _depth++;
      try {
          evaluator.executeBlock(declaration.body.declarations, scope);
      } on ReturnSignal catch (r) {
          return r.value;
      } finally {
          _depth--;
      }
      return null; // fell off the end
  }

  @override
  String toString() => '<fn ${declaration.name.lexeme}>';
}
