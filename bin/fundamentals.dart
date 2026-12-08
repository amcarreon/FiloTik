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
    // TODO: whiletch (while)
    void _executeWhile(WhileStatement node) =>
        throw UnimplementedError('whiletch is not supported yet');

    // TODO: forda (for), run directly instead of desugared so oops (continue) still runs the increment
    void _executeFor(ForStatement node) =>
        throw UnimplementedError('forda is not supported yet');

    // TODO: aynakatulog (break)
    void _executeBreak(BreakStatement node) =>
        throw UnimplementedError('aynakatulog is not supported yet');

    // TODO: oops (continue)
    void _executeContinue(ContStatement node) =>
        throw UnimplementedError('oops is not supported yet');

    // FUNCTIONS
    // TODO: avisala (function declaration), a Callable that keeps its defining environment
    void _executeFuncDecl(FuncDeclaration node) =>
        throw UnimplementedError('avisala is not supported yet');

    // TODO: ohsimon (return)
    void _executeReturn(RetStatement node) =>
        throw UnimplementedError('ohsimon is not supported yet');
}

// NATIVE FUNCTIONS
// TODO: at least two Callables written in Dart (a clock, and a type query),
// defined in the global environment before any user code runs
