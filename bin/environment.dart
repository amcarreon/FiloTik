import 'token.dart';
import 'runtime_errors.dart';

class Environment {
	final Environment? parent;  // nullable for global scope
	final Map<String, Object?> _values = {};

	// CONSTRUCTOR: no parent if global scope, child's parent is global, and so on
  // evaluator makes a new environment if it enters a block
	Environment([this.parent]);

	// declare a new variable in this scope only
	void define(String name, Object? value) {
    _values[name] = value;
  }

  /*
    STATE AFTER define example: 
    global.define('x', 6); and child.define('x', 7);
        global: { x: 6 }
        child: { x: 7}
  */

  // get the value of a variable, searching outward
  Object? get(Token name) {
    if (_values.containsKey(name.lexeme)) return _values[name.lexeme];
    if (parent != null) return parent!.get(name);
    throw RuntimeError(name, "Undefined variable '${name.lexeme}'.");
  }

  // assign value to existing variable, searching outward if needed
  void assign(Token name, Object? value) {
    if (_values.containsKey(name.lexeme)) {
      _values[name.lexeme] = value;
      return;
    } else if (parent != null) {
      parent!.assign(name, value);
      return;
    } else {
      throw RuntimeError(name, "Undefined variable '${name.lexeme}'.");
    }
  }

  
}
