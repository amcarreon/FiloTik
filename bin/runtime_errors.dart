import 'token.dart';

// an error found while evaluating, the token gives the line number
class RuntimeError implements Exception {
    final Token token;
    final String message;
    RuntimeError(this.token, this.message);

    @override
    String toString() {
        // TODO: [line 1] Runtime error: Operands must be numbers.
        // hint: ParseError in parser.dart builds almost the same text
        // hint: the line number is in token.line
        throw UnimplementedError('RuntimeError.toString');
    }
}
