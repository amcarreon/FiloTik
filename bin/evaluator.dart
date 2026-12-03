import 'ast_nodes.dart';
import 'runtime_errors.dart';
import 'token.dart';

// walks the tree from the parser and returns values
// waley = null, omsim/nonsince = bool, numbers = num, strings = String
class Evaluator {
    Object? evaluate(Expression e) {
        switch (e) {
            // (node with no children): the parser already stored the value
            case Literal node:
                return node.value;

            case Grouping node:
                return evaluate(node.expression);

            // (node with one child): evaluate the child, then apply the operator
            case Unary node:
                final right = evaluate(node.right);
                return _unary(node.operator, right);

            // (node with two children): left before right, this order is part of the language
            case Binary node:
                final left = evaluate(node.left);
                final right = evaluate(node.right);
                return _binary(node.operator, left, right);

            // not like Binary: the right side may never be evaluated (short-circuit)
            case Logical node:
                final left = evaluate(node.left);

                // "o" is already true when left is truthy, so right is skipped
                if (node.operator.type == TokenType.logicOr) {
                    if (_isTruthy(left)) return true;
                    return _isTruthy(evaluate(node.right));
                }

                if (node.operator.type == TokenType.logicAnd) {
                    if (!_isTruthy(left)) return false;
                    return _isTruthy(evaluate(node.right));
                }

            case Index node:
                final target = evaluate(node.target);
                final index = evaluate(node.index);
                return _index(node.bracket, target, index);

            // (node that is always an error for now): no variables until Lab 4
            case Variable node:
                throw RuntimeError(node.name, "Undefined variable '${node.name.lexeme}'.");

            case Assignment node:
                // TODO: same as Variable
                // hint: there is nothing to assign to yet, so do not evaluate node.value
                throw UnimplementedError('Assignment');

            case Call node:
                // TODO: same as Variable, but for functions (Lab 5)
                throw UnimplementedError('Call');

            case Input node:
                // TODO: show the prompt if there is one, then return the line that was typed
                // hint: node.prompt can be null, check before evaluating (node.prompt!)
                // hint: import dart:io, then stdout.write(...) and stdin.readLineSync()
                // hint: the prompt is a value, so print it through stringify()
                throw UnimplementedError('Input');
        }
    }

    // (helper): applies a unary operator to a value
    Object? _unary(Token op, Object? right) {
        switch (op.type) {
            // check the value first, then compute
            case TokenType.sub:
                if (right is num) return -right;
                throw RuntimeError(op, 'Operand must be a number.');

            case TokenType.logicNot:
                // TODO: mama_mo
                // hint: never an error, any value is either truthy or not
                // hint: one line with _isTruthy
                throw UnimplementedError('not');

            default:
                throw UnimplementedError('unary ${op.lexeme}');
        }
    }

    // (helper): applies a binary operator to two values
    Object? _binary(Token op, Object? left, Object? right) {
        switch (op.type) {
            // ARITHMETIC: needs two numbers, returns a number

            // _numbers checks both sides and gives them back as num
            case TokenType.sub:
                final (l, r) = _numbers(op, left, right);
                return l - r;

            case TokenType.mult:
                // TODO
                // hint: same two lines as sub
                throw UnimplementedError('*');

            case TokenType.div:
                // TODO
                // hint: _numbers first, then if (r == 0) throw a RuntimeError, then divide
                // hint: 6 / 2 is 3.0 in Dart, let stringify deal with the .0
                throw UnimplementedError('/');

            case TokenType.modulo:
                // TODO
                // hint: same shape as div, the zero check matters more here (5 % 0 crashes Dart)
                // hint: -7 % 3 is 2 in Dart, not -1, so write it in the README
                throw UnimplementedError('%');

            case TokenType.exponent:
                // TODO
                // hint: import dart:math, then pow(l.toDouble(), r)
                // hint: without toDouble(), pow(2, 64) overflows to 0
                // hint: 0 ^ -1 is Infinity and (-8) ^ 0.5 is NaN, decide if those are errors
                throw UnimplementedError('^');

            case TokenType.add:
                // TODO: the only operator that takes two kinds of operands
                // hint: do not use _numbers, its error message is wrong for +
                // hint: if (left is num && right is num) ...
                // hint: if (left is String && right is String) ...
                // hint: anything left over: 'Operands must be two numbers or two strings.'
                throw UnimplementedError('+');

            // COMPARISON: needs two numbers, returns a bool

            // same as sub, only the operator changes
            case TokenType.less:
                final (l, r) = _numbers(op, left, right);
                return l < r;

            case TokenType.lessEqual:
                // TODO
                throw UnimplementedError('<=');

            case TokenType.greater:
                // TODO
                throw UnimplementedError('>');

            case TokenType.greaterEqual:
                // TODO
                throw UnimplementedError('>=');

            // EQUALITY: any two values, returns a bool, never an error

            // Dart == compares strings by content, and different types are just false
            case TokenType.equalEqual:
                return left == right;

            case TokenType.notEqual:
                // TODO
                // hint: no type check here either
                throw UnimplementedError('!=');

            default:
                throw UnimplementedError('binary ${op.lexeme}');
        }
    }

    // (helper): checks the string and index, then gets one character
    String _index(Token bracket, Object? target, Object? index) {
        if (target is! String) throw RuntimeError(bracket, 'Only strings can be indexed.');
        // 4 / 2 is 2.0 in Dart but prints as 2, so whole doubles are allowed
        if (index is! num || index % 1 != 0) throw RuntimeError(bracket, 'Index must be a whole number.');

        // runes, so an emoji counts as one character
        final characters = target.runes.toList();
        if (index < 0 || index >= characters.length) throw RuntimeError(bracket, 'Index out of range.');
        return String.fromCharCode(characters[index.toInt()]);
    }

    // (helper): the only place that decides what counts as true
    bool _isTruthy(Object? value) => value != null && value != false;

    // (helper): the only type check for operators that need two numbers
    (num, num) _numbers(Token op, Object? left, Object? right) {
        if (left is num && right is num) return (left, right);
        throw RuntimeError(op, 'Operands must be numbers.');
    }

    // (helper): the only place that decides how a value prints
    String stringify(Object? value) {
        if (value == null) return 'waley';
        if (value is bool) return value ? 'omsim' : 'nonsince';

        final text = value.toString();
        if (value is num && text.endsWith('.0')) return text.substring(0, text.length - 2);
        return text; // strings print without quotes
    }
}
