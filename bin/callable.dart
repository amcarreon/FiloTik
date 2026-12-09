import 'evaluator.dart';

// anything yoohoo can call: user functions (avisala) and native functions
// the evaluator checks "is it callable" and arity in one place, so every
// kind of function gets the same checks
abstract class Callable {
  // how many arguments a call must pass, or -1 if it takes any number
  int get arity;

  // runs the function with already-evaluated arguments and gives its result
  // a native rejects bad arguments by throwing ArgumentError; the call site
  // turns it into a runtime error carrying the call's line
  Object? call(Evaluator evaluator, List<Object?> arguments);
}
