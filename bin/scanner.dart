import 'token.dart';

class Scanner {
    /* 
    Changed current to column to make it clear if we are referring to
    the character before/on/after the current character.
    In this case, we refer to the character ON.
    */
    final String source;
    int start = 0;
    int column = 0;
    int line = 1;

    bool errorFlag = false;

    List<(int, int, String)> errorLines = [];
    List<Token> tokens = [];

    Scanner(this.source);

    void scanTokens(){
        // start marks thee beginning of thee next token before scanning it
        while(!_isAtEnd()){
            start = column;
            scanToken();
        }

        // EOF is added after every character in thee source has been checked
        tokens.add(Token(TokenType.termFile, '', null, line));
    }

    void scanToken(){
        final character = _advance();

        if (_isDigit(character)){
            _scanNumber();
            return;
        }
        
        if (_isAlphabet(character)){
            _scanIdentifier();
            return;
        }
        
        if (character == '"'){
            _scanString();
            return;
        }

        _scanSymbol(character);
    }

    void _addToken(TokenType type, [Object? literal]){
        // thee lexeme is thee exact source text, while literal is its converted value
        final lexeme = source.substring(start, column); 
        var token;
        if (type == TokenType.number_int || type == TokenType.number_float || type == TokenType.string){
            token = Token(type, lexeme, literal, line);
        }else{
            token = Token(type, lexeme, null, line);
        }
        
        tokens.add(token);
    }

    // errorType: 1 unrecognized character, 2 unterminated string,
    // 3 invalid number, 4 unterminated block comment
    void _addError(int errorType, int errorLine, String text) {
        errorFlag = true;
        errorLines.add((errorType, errorLine, text));
    }

    void _scanSymbol(String character){
        switch(character){
            // these charactrs do not createe tokens by themselves
            case ' ':
                break;
            case '\r':
            case '\t':
                break;
            case '\n':
                line++;
                break;
            // a written \n is treated as a line break in the source
            case '\\':
                if (_peek() == 'n') {
                    line++;
                    _advance();
                    break;
                }
                continue other;
            case '=':
                _addToken(_match('=') ? TokenType.equalEqual : TokenType.equal, character);
                break;
            case '!':
                _addToken(_match('=') ? TokenType.notEqual : TokenType.not, character);
                break;
            case '<':
                _addToken(_match('=') ? TokenType.lessEqual : TokenType.less, character);
                break;
            case '>':
                _addToken(_match('=') ? TokenType.greaterEqual : TokenType.greater, character);
                break;
            case ';':
                if (_match(';')) {
                  _addToken(TokenType.termStatement);
                  break;
                }
                // a lone ; is not a token
                continue other;
            case ':':
                if (source.startsWith('IYKYK', column)) {
                  column += 'IYKYK'.length;
                  _addToken(TokenType.commentMultiLineEnd);
                  break;
                }
                continue other;
            // others
            other:
            default:
                // anything not recognized by the scanner is an error
                final tokenType = Symbols[character];
                if (tokenType != null) {
                  _addToken(tokenType, character);
                  break;
                }
                _addError(1, line, character);
                _addToken(TokenType.unkCHAR, character);
        }
    }

    void _scanNumber(){
        // keep reading so integers and decimals stay in one token
        while(_isDigit(_peek()) || _peek() == '.'){
            _advance();
        }
        
        final number = source.substring(start, column);
        final isFloat = number.contains('.');
        final value = isFloat ? double.tryParse(number) : int.tryParse(number);

        // 1.2.3, or an integer that does not fit in 64 bits
        if (value == null) {
            _addError(3, line, number);
            return;
        }
        _addToken(isFloat ? TokenType.number_float : TokenType.number_int, value);
    }

    void _scanIdentifier(){
        while(_isAlphabet(_peek()) || _isDigit(_peek()) || "_" == _peek()){
            _advance();
        }

        // SKL; and SKL: are the only words that end in punctuation
        if (source.substring(start, column) == 'SKL' && (_peek() == ';' || _peek() == ':')) {
            _advance();
        }

        final identifier = source.substring(start, column);
        final keyword = Keywords[identifier];

        if (keyword == TokenType.commentMultiLineStart) {
            // ignore everything until thee block comment closing marker appears
            final openingLine = line;
            while (!source.startsWith(':IYKYK', column)) {
                if (_isAtEnd()) {
                    _addError(4, openingLine, identifier);
                    return;
                }
                if (_peek() == '\n') line++;
                _advance();
            }
            column += ':IYKYK'.length;
            return;
        }
        if (keyword == TokenType.commentLine) {
            while (_peek() != '\n' && !_isAtEnd()) {
                _advance();
            }
            return;
        }

        if(keyword != null){
            _addToken(keyword, identifier);
        } else {
            _addToken(TokenType.identifier, identifier);
        }
    }

    void _scanString(){
        final openingLine = line;
        // escaped quotes do not close thee string, so consume them as a pair
        while(_peek() != '"' && !_isAtEnd()){
            if(_peek() == '\\'){
                _advance(); // consume the backslash
                if (_isAtEnd()) {
                    break;
                }
            }
            // only a real line break moves the line; an escaped \n does not
            if (_peek() == '\n') line++;
            _advance();
        }

        if(_isAtEnd()){
            // reaching EOF here means thee opening quote had no matching quote
            _addError(2, openingLine, source.substring(start, column));
        }else{
            _advance(); // consume closing "
            // remove thee quotes and turn supported escape sequences into values
            // one pass, so a backslash from \\ is not reused to form another escape
            // a Windows line break (\r\n) counts as one \n, so the value is the same on every OS
            final value = source.substring(start + 1, column - 1).replaceAll('\r\n', '\n').replaceAllMapped(
                RegExp(r'\\(["\\n])'),
                (match) => match[1] == 'n' ? '\n' : match[1]!,
            );
            _addToken(TokenType.string, value);
        }


        
    }

    String _peek() {
        // look at the current character without moving the scanner
        if (_isAtEnd()) return '\u0000';
        return source.substring(column, column + 1);
    }

    String _advance() {
        // return the current character, then move to the next one
        final character = source.substring(column, column + 1);
        column++;
        return character;
    }

    bool _match(String expected){
        // check the current character and consume it only when it matches
        if (_isAtEnd()) return false;
        if (source[column] != expected) return false;

        column++;
        return true;
    }

    bool _isAlphabet(String character){
        final codeUnit = character.codeUnits.first;
        return (codeUnit >= 'a'.codeUnits.first && codeUnit <= 'z'.codeUnits.first) || (codeUnit >= 'A'.codeUnits.first && codeUnit <= 'Z'.codeUnits.first);

    }
    bool _isDigit(String character){
        return character.codeUnits.first >= '0'.codeUnits.first && character.codeUnits.first<= '9'.codeUnits.first;
    }
    bool _isAtEnd(){return column >= source.length;}
}