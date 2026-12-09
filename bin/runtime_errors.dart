import 'token.dart';

// an error found while evaluating, the token gives the line number
class RuntimeError implements Exception {
    final Token token;
    final String message;
    RuntimeError(this.token, this.message);

    @override
    String toString() => '[line ${token.line}] Runtime error: $message';
}
