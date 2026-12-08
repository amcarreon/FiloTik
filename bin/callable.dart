import 'evaluator.dart';

// anything yoohoo can call: user functions (avisala) and native functions
// the evaluator checks "is it callable" and arity in one place, so every
// kind of function gets the same checks
abstract class Callable {
  // how many arguments a call must pass
  int get arity;

  // runs the function with already-evaluated arguments and gives its result
  Object? call(Evaluator evaluator, List<Object?> arguments);
}
