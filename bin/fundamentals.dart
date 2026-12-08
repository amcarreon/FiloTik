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
      if (arguments.length != callee.arity) {
          throw RuntimeError(node.name, "Expected ${callee.arity} arguments but got ${arguments.length}.");
      }

      return callee.call(this, arguments);
    }

  // NATIVE FUNCTIONS
  // TODO: at least two Callables written in Dart (a clock, and a type query),
  // defined in the global environment before any user code runs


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


// class NativeClock implements Callable {
//   // TODO: 
//   /*
//   NativeClock implements Callable:
//       function arity(): return 0
//       function call(interpreter, arguments):
//           return currentTimeInSeconds()      // host language does the work

//   */
// }
