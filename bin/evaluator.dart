import 'ast_nodes.dart';
import 'runtime_errors.dart';
import 'token.dart';
import 'dart:math';
import 'dart:io';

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

                throw RuntimeError(node.operator, "Unknown logical operator: '${node.operator.lexeme}'.");

            case Index node:
                final target = evaluate(node.target);
                final index = evaluate(node.index);
                return _index(node.bracket, target, index);

            // (node that is always an error for now): no variables until Lab 4
            case Variable node:
                //throw RuntimeError(node.name, "Undefined variable: '${node.name.lexeme}'.");
                throw UnimplementedError('Variable');

            // unimplemented cases throws runtime error as they are not yet supported as of now
            case Assignment node:
                // TODO: same as Variable
                // nothing to assign to yet, so do not evaluate node.value
                // throw RuntimeError(node.name, 'Assignment is not yet implemented.');
                throw UnimplementedError('Assignment');
            case Call node:
                // TODO: same as Variable, but for functions (Lab 5)
                //throw RuntimeError(node.name, 'Function call is not yet implemented.');
                throw UnimplementedError('Call');
                
            case Input node:
                final prompt = node.prompt;
                if (prompt != null) stdout.write(stringify(evaluate(prompt)));
                return stdin.readLineSync();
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
                return !_isTruthy(right);

            default:
                throw RuntimeError(op, "Unknown unary operator: '${op.lexeme}'.");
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
                final (l, r) = _numbers(op, left, right);
                return l * r;

            // undefined at divided by 0: RuntimeError
            case TokenType.div:
                final (l, r) = _numbers(op, left, right);
                if (r == 0) throw RuntimeError(op, 'Cannot divide the number by 0.');
                return l / r;

            // division by 0 is error, cannot determine remainder: RuntimeError
            case TokenType.modulo:
                final (l, r) = _numbers(op, left, right);
                if (r == 0) throw RuntimeError(op, 'Cannot take a remainder by 0.');
                return l % r;

            // infinite or NaN result throws error
            case TokenType.exponent:
                final (l, r) = _numbers(op, left, right);
                final result = pow(l.toDouble(), r).toDouble();
                
                if (result.isNaN) throw RuntimeError(op, 'Result of the exponent is not a number.');
                if (result.isInfinite) throw RuntimeError(op, 'Result of the exponent is infinity.');

                return result;

            case TokenType.add:
                // addition of two numbers evaluates their sum
                if (left is num && right is num) return left + right;
                // addition of two strings concatenates them
                if (left is String && right is String) return left + right;
                throw RuntimeError(op, 'Operands must be two numbers or two strings.');

            // COMPARISON: needs two numbers, returns a bool
            case TokenType.less:
                final (l, r) = _numbers(op, left, right);
                return l < r;

            case TokenType.lessEqual:
                final (l, r) = _numbers(op, left, right);
                return l <= r;

            case TokenType.greater:
                final (l, r) = _numbers(op, left, right);
                return l > r;

            case TokenType.greaterEqual:
                final (l, r) = _numbers(op, left, right);
                return l >= r;

            // EQUALITY: any two values, returns a bool, never an error
            // Dart == compares strings by content, and different types are just false
            case TokenType.equalEqual:
                return left == right;

            case TokenType.notEqual:
                return left != right;

            default:
                throw RuntimeError(op, "Unknown binary operator: '${op.lexeme}'.");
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
