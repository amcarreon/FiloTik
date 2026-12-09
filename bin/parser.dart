import 'token.dart';
import 'ast_nodes.dart';

class ParseError implements Exception {
  final Token token;
  final String message;
  ParseError(this.token, this.message);

  @override
  String toString() {
    final where = token.type == TokenType.termFile ? 'end' : "'${token.lexeme}'";
    return '[line ${token.line}] Error at $where: $message';
  }
}


class Parser {
  final List<Token> tokens;
  Parser(this.tokens);
  int _current = 0;
  final errors = <ParseError>[];

  // how many function bodies and loop bodies enclose the current token,
  // so ohsimon outside a function and aynakatulog/oops outside a loop are rejected before running
  int _funcDepth = 0;
  int _loopDepth = 0;
  
  // helper functions
  Token _peek() => tokens[_current]; // reading current token, not consumed

  Token _previous() => tokens[_current - 1];

  Token _advance() {
      if (!_isAtEnd()) _current++;
      
      return _previous();
  }

  Token _consume(TokenType type, String message) {
      if (_check(type)) return _advance();
      throw ParseError(_peek(), message);
  }

  bool _isAtEnd() => _peek().type == TokenType.termFile; // EOF

  bool _check(TokenType type) {
      if (_isAtEnd()) return false;
      return _peek().type == type;
  }

  bool _match(List<TokenType> types) {
      for (final type in types) {
          if (_check(type)) {
              _advance();
              return true;
          }
      }
      return false;
  }


// parsing

  Program parse() {
    // program       → declaration* EOF
    final declarations = <Declaration>[];

    while (!_isAtEnd()) {
      try {
        declarations.add(_parseDeclaration());
      } on ParseError catch (error) {
        errors.add(error);
        _synchronize();
        // no open block here, so a leftover '}' must be consumed or we loop forever
        _match([TokenType.curlyR]);
      }
    } 
    
    return Program(declarations);
  }

  // skip past the next ';;', or stop before '}' so the enclosing block can close
  void _synchronize() {
    while (!_isAtEnd() && !_check(TokenType.termStatement) && !_check(TokenType.curlyR)) {
      _advance();
    }

    _match([TokenType.termStatement]);
  }

// statements
  Declaration _parseDeclaration() {
    // declaration   → var_decl | func_decl | statement 
    if(_match([TokenType.varDeclare])) return _parseVarDeclaration(); // "ang"
    if(_match([TokenType.funcDeclare])) return _parseFuncDeclaration(); // "avisala"
    return _parseStatement();
  }

  Declaration _parseVarDeclaration() {
    // var_decl      → "ang" IDENTIFIER "=" expression ";;"
    final name = _consume(TokenType.identifier, "Expect variable name");
    _consume(TokenType.equal, "Expect '${TokenType.equal.lexeme}' after variable name");
  
    final init = _parseExpression();
    _consume(TokenType.termStatement, "Expect '${TokenType.termStatement.lexeme}' after variable declaration");
    
    return VarDeclaration(name, init);
  }

  Declaration _parseFuncDeclaration() {
    //_func_decl     → "avisala" IDENTIFIER "(" parameters? ")" block
    final name = _consume(TokenType.identifier, "Expect function name"); 
    _consume(TokenType.parenL, "Expect '${TokenType.parenL.lexeme}' after function name"); 
    
    final params = <Token>[];
    if (!_check(TokenType.parenR)) params.addAll(_parseParams());

    _consume(TokenType.parenR, "Expect '${TokenType.parenR.lexeme}' after parameters");

    // a loop around the declaration does not reach into the body,
    // so aynakatulog inside a function cannot break the caller's loop
    final outerLoops = _loopDepth;
    _loopDepth = 0;
    _funcDepth++;
    final BlockStatement body;
    try {
      body = _parseBlock();
    } finally {
      _funcDepth--;
      _loopDepth = outerLoops;
    }

    return FuncDeclaration(name, params, body);
  }

  List<Token> _parseParams() {
    // parameters    → IDENTIFIER ( "," IDENTIFIER )*
    final params = <Token>[_consume(TokenType.identifier, "Expect parameter name"),];

    while (_match([TokenType.comma])) {
      params.add(_consume(TokenType.identifier, "Expect parameter name"));
    }
    
    return params;
  }

  Statement _parseStatement() {
    /* statement  → expr_stmt
                  | print_stmt 
                  | cond_stmt 
                  | while_stmt 
                  | for_stmt
                  | return_stmt
                  | break_stmt
                  | continue_stmt
                  | block
    */

    if (_match([TokenType.funcPrint])) return _parsePrint();

    if (_match([TokenType.condIf])) return _parseCond();

    if (_match([TokenType.repWhile])) return _parseWhileLoop();

    if (_match([TokenType.repFor])) return _parseForLoop();

    if (_match([TokenType.funcReturn])) return _parseReturn();

    if (_match([TokenType.repBreak])) {
      // break_stmt    → "aynakatulog" ";;"
      _requireLoop(_previous());
      _consume(TokenType.termStatement, "Expect '${TokenType.termStatement.lexeme}' after '${TokenType.repBreak.lexeme}'");
      return BreakStatement();
    }

    if (_match([TokenType.repContinue])) {
      // continue_stmt → "oops" ";;"
      _requireLoop(_previous());
      _consume(TokenType.termStatement, "Expect '${TokenType.termStatement.lexeme}' after '${TokenType.repContinue.lexeme}'");
      return ContStatement();
    }
    
    if (_check(TokenType.curlyL)) return _parseBlock();

    return _parseExprStatement();
  }

  Statement _parseExprStatement() {
    // expr_stmt     → expression ";;"
    final expr = _parseExpression();
    _consume(TokenType.termStatement, "Expect '${TokenType.termStatement.lexeme}' after expression");

    return ExprStatement(expr);
  }

  Statement _parsePrint() {
    // print_stmt    → "imnida" expression ";;"
    final expr = _parseExpression();

    _consume(TokenType.termStatement, "Expect '${TokenType.termStatement.lexeme}' after the statement");

    return PrintStatement(expr);
  }

  Statement _parseCond() {
    /* cond_stmt  → "pwidi" "(" expression ")" block
                  ( "piro" "(" expression ")" block )*
                  ( "dipindi" block )?
    */
    _consume(TokenType.parenL, "Expect '${TokenType.parenL.lexeme}' after '${TokenType.condIf.lexeme}'");
    
    final condition = _parseExpression();

    _consume(TokenType.parenR, "Expect '${TokenType.parenR.lexeme}' after condition");

    final elifBranches = <(Expression, Statement)>[(condition, _parseBlock()),];
    while (_match([TokenType.condIfelse])) {
      _consume(TokenType.parenL, "Expect '${TokenType.parenL.lexeme}' after '${TokenType.condIfelse.lexeme}'");

      final nextCond = _parseExpression();

      _consume(TokenType.parenR, "Expect '${TokenType.parenR.lexeme}' after condition");

      elifBranches.add((nextCond, _parseBlock()));
    }

    Statement? elseBranch;
    if(_match([TokenType.condElse])) elseBranch = _parseBlock();

    return CondStatement(elifBranches, elseBranch);
  }

  Statement _parseWhileLoop() {
    // while_stmt    → "whiletch" "(" expression ")" statement
    _consume(TokenType.parenL, "Expect '${TokenType.parenL.lexeme}' after '${TokenType.repWhile.lexeme}'");
    
    final condition = _parseExpression();
    _consume(TokenType.parenR, "Expect '${TokenType.parenR.lexeme}' after condition");

    return WhileStatement(condition, _parseLoopBody());
  }

  // parses a loop body with the loop counted, so aynakatulog and oops inside it are legal
  Statement _parseLoopBody() {
    _loopDepth++;
    try {
      return _parseStatement();
    } finally {
      _loopDepth--;
    }
  }

  // aynakatulog and oops only mean something inside a loop; the error is recorded
  // without throwing because the statement itself is well formed, so parsing goes on
  void _requireLoop(Token keyword) {
    if (_loopDepth == 0) errors.add(ParseError(keyword, "Can't use '${keyword.lexeme}' outside a loop"));
  }

  Statement _parseForLoop() {
    /* for_stmt  → "forda" "(" ( var_decl | expr_stmt | ";;" )
                    expression? ";;" expression? ")" statement
    */
    _consume(TokenType.parenL, "Expect '${TokenType.parenL.lexeme}' after '${TokenType.repFor.lexeme}'");
    
    Declaration? init;

    if (_match([TokenType.termStatement])) {
      init = null;
    } else if (_match([TokenType.varDeclare])) {
      init = _parseVarDeclaration();
    } else {
      init = _parseExprStatement();
    }

    Expression? condition;

    if (!_check(TokenType.termStatement)) condition = _parseExpression();
    _consume(TokenType.termStatement, "Expect '${TokenType.termStatement.lexeme}' after loop condition");

    Expression? step;

    if (!_check(TokenType.parenR)) step = _parseExpression();
    _consume(TokenType.parenR, "Expect '${TokenType.parenR.lexeme}' after for clause");

    return ForStatement(init, condition, step, _parseLoopBody());
  }

  Statement _parseReturn() {
    // return_stmt   → "ohsimon" expression? ";;"
    final keyword = _previous();
    if (_funcDepth == 0) errors.add(ParseError(keyword, "Can't use '${keyword.lexeme}' outside a function"));

    Expression? value;
    
    if (!_check(TokenType.termStatement)) value = _parseExpression();

    _consume(TokenType.termStatement, "Expect '${TokenType.termStatement.lexeme}' after '${TokenType.funcReturn.lexeme}'");

    return RetStatement(value);
  }


  BlockStatement _parseBlock() {
    // block         → "{" declaration* "}"
    _consume(TokenType.curlyL, "Expect '${TokenType.curlyL.lexeme}' before block body");

    final contents = <Declaration>[];

    while (!_check(TokenType.curlyR) && !_isAtEnd()) {
      try {
        contents.add(_parseDeclaration());
      } on ParseError catch (error) {
        errors.add(error);
        _synchronize();
      }
    }

    _consume(TokenType.curlyR, "Expect '${TokenType.curlyR.lexeme}' after block body");

    return BlockStatement(contents);
  }
  
  // expressions
  Expression _parseExpression() => _parseAssignment();

  Expression _parseAssignment() {
    // assignment → IDENTIFIER "=" assignment | logicalOR
    // Start with _parseLogicalOR(); if the left side is an identifier and
    // an "=" follows, recursively parse the right side as an assignment.
    var expression = _parseLogicalOR();

    if (!_match([TokenType.equal])) return expression;

    final equals = _previous();
    final value = _parseAssignment();

    if (expression is! Variable) {
      throw ParseError(equals, 'Invalid assignment target');
    }

    return Assignment(expression.name, value);
  }

  Expression _parseLogicalOR() {
    // logicalOR → logicalAND ( "o" logicalAND )*
    // Parse the first _parseLogicalAND(), then consume repeated logicOr
    // operators and parse each right operand with _parseLogicalAND().
    
    var expression = _parseLogicalAND();

    while (_match([TokenType.logicOr])){
      final operator = _previous();
      final right = _parseLogicalAND();

      expression = Logical(expression,operator,right);
    }
    return expression;
  }

  Expression _parseLogicalAND() {
    // logicalAND → equality ( "at" equality )*
    // Parse the first _parseEquality(), then consume repeated logicAnd
    // operators and parse each right operand with _parseEquality().
    var expression = _parseEquality();

    while (_match([TokenType.logicAnd])){
      final operator = _previous();
      final right = _parseEquality();

      expression = Logical(expression,operator,right);
    }
    return expression;

  }

  Expression _parseEquality() {
    // equality → comparison ( ( "!=" | "==" ) comparison )*
    // Parse comparison operands and consume TokenType.notEqual or
    // TokenType.equalEqual between them.

    var expression = _parseComparison();

    while (_match([TokenType.notEqual,TokenType.equalEqual])){
      final operator = _previous();
      final right = _parseComparison();

      expression = Binary(expression,operator,right);
    }

    return expression;
  }

  Expression _parseComparison() {
    // comparison → term ( ( ">" | ">=" | "<" | "<=" ) term )*
    // Parse term operands and consume the four relational operator tokens.
    var expression = _parseTerm();

    while (_match([TokenType.greater,
    TokenType.greaterEqual,
    TokenType.less,
    TokenType.lessEqual,
    ]))
    {
      final operator = _previous();
      final right = _parseTerm();

      expression = Binary(expression,operator,right);
    }

    return expression;

  }

  Expression _parseTerm() {
    // term → factor ( ( "-" | "+" ) factor )*
    // Parse factor operands and consume TokenType.sub or TokenType.add.
    var expression = _parseFactor();

    while (_match([TokenType.sub,TokenType.add]))
    {
      final operator = _previous();
      final right = _parseFactor();

      expression = Binary(expression,operator,right);
    }

    return expression;
  }

  Expression _parseFactor() {
    // factor → exponent ( ( "/" | "*" | "%" ) exponent )*
    // Parse exponent operands and consume TokenType.div, mult, or modulo.
    var expression = _parseExponent();

    while (_match([TokenType.div,
    TokenType.mult,
    TokenType.modulo,
    ]))
    {
      final operator = _previous();
      final right = _parseExponent();

      expression = Binary(expression,operator,right);
    }

    return expression;
  
  }

  Expression _parseExponent() {
    // exponent → unary "^" exponent | unary
    // Parse _parseUnary(); for "^", recursively parse the right side with
    // _parseExponent() so exponentiation remains right-associative.

    var expression = _parseUnary();

    if (_match([TokenType.exponent]))
    {
      final operator = _previous();
      final right = _parseExponent();

      expression = Binary(expression,operator,right);
    }

    return expression;
  
  }

  Expression _parseUnary() {
    // unary → ( "mama_mo" | "-" ) unary | index
    // If TokenType.logicNot or a negating sub is present, recursively
    // parse _parseUnary(); otherwise delegate to _parseIndex().
    if (_match([TokenType.logicNot, TokenType.sub]))
    {
      final operator = _previous();
      final right = _parseUnary();

      return Unary(operator,right);
    }

    return _parseIndex();
  }

  Expression _parseIndex() {
    // index → primary ( "[" expression "]" )*
    // Each "[" indexes everything parsed so far, so a[0][1] is (a[0])[1].
    var expression = _parsePrimary();

    while (_match([TokenType.bracketL])) {
      final bracket = _previous();
      final index = _parseExpression();
      _consume(TokenType.bracketR, "Expect '${TokenType.bracketR.lexeme}' after index");

      expression = Index(expression, bracket, index);
    }

    return expression;
  }

  Expression _parsePrimary() {
    // primary → NUMBER_FLOAT | NUMBER_INT | STRING | IDENTIFIER
    //            | "omsim" | "nonsince" | "waley"
    //            | func_call | input | "(" expression ")"
    // Consume literals and identifiers directly; delegate funcCall to
    // _parseFuncCall(), funcScan to _parseInput(), and grouped expressions
    // to _parseExpression() between parentheses.
    
    if (_match([TokenType.funcCall])){
      return _parseFuncCall();
    }

    
    if (_match([TokenType.funcScan])){
      return _parseInput();
    }

    
    if (_match([TokenType.number_float,
    TokenType.number_int,
    TokenType.string
    ])){
      return Literal(_previous().literal);
    }

    
    if (_match([TokenType.boolTrue])){
      return Literal(true);
    }

    
    if (_match([TokenType.boolFalse])){
      return Literal(false);
    }

    
    if (_match([TokenType.typeNull])){
      return Literal(null);
    }

    if (_match([TokenType.identifier])) {
      return Variable(_previous());
    }

    if (_match([TokenType.parenL])) {
      final expression = _parseExpression();

      _consume(
        TokenType.parenR,
        "Expect '${TokenType.parenR.lexeme}' after expression",
      );

      return Grouping(expression);
    }

    throw ParseError(_peek(), 'Expect expression');
  }

  Expression _parseFuncCall() {
    //_consume(TokenType.funcCall, "Expect '${TokenType.funcCall}'");

    final name = _consume(TokenType.identifier, "Expect function name after '${TokenType.funcCall.lexeme}'");

    _consume(TokenType.parenL, "Expect '${TokenType.parenL.lexeme}' after function name");

    var args = <Expression>[];

    if (!_check(TokenType.parenR)) args = _parseArguments();

    _consume(TokenType.parenR, "Expect '${TokenType.parenR.lexeme}' after arguments");

    return Call(name, args);    
  }

  List<Expression> _parseArguments() {
    // arguments → expression ( "," expression )*
    // Parse one _parseExpression(), then consume each comma and parse the
    // next expression until the closing parenthesis.
    final args = <Expression>[_parseExpression()];

    while(_match([TokenType.comma])){
      args.add(_parseExpression());
    } 
    return args;
  }

  Expression _parseInput() {
    //_consume(TokenType.funcScan, "Expect '${TokenType.funcScan}'");
    _consume(TokenType.parenL, "Expect '${TokenType.parenL.lexeme}' after '${TokenType.funcScan.lexeme}'");
    
    Expression? userInput;

    if (!_check(TokenType.parenR)) userInput = _parseExpression();

    _consume(TokenType.parenR, "Expect '${TokenType.parenR.lexeme}' after input");

    return Input(userInput);
  }
}