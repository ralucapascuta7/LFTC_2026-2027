%{
#include <stdio.h>
#include "parser.tab.h"

#define YY_DECL int flex_lex(void)
%}

%option noyywrap
%option yylineno
%option nounput noinput

%%

[ \t\r\n]+                  { /* ignore whitespace */ }

"when"                      { return WHEN; }
"as"                        { return AS; }
"emit"                      { return EMIT; }
"if"                        { return IF; }
"else"                      { return ELSE; }
"for"                       { return FOR; }
"in"                        { return IN; }
"read"                      { return READ; }
"show"                      { return SHOW; }
"lamp"                      { return LAMP; }
"brightness"                { return BRIGHTNESS; }
"color"                     { return COLOR; }
"and"                       { return AND; }
"or"                        { return OR; }
"end"                       { return END; }

"=="                        { return EQ; }
"!="                        { return NEQ; }
"<="                        { return LE; }
">="                        { return GE; }
"+"                         { return PLUS; }
"-"                         { return MINUS; }
"*"                         { return MUL; }
"/"                         { return DIV; }
"="                         { return ASSIGN; }
"<"                         { return LT; }
">"                         { return GT; }
":"                         { return COLON; }
","                         { return COMMA; }
"["                         { return LBRACKET; }
"]"                         { return RBRACKET; }
"("                         { return LPAREN; }
")"                         { return RPAREN; }

[0-9]+[A-Za-z_][A-Za-z0-9_]* {
    fprintf(stderr, "Lexical error at line %d: invalid identifier '%s'\n", yylineno, yytext);
    return LEX_ERROR;
}
[A-Za-z][A-Za-z0-9_]*       { return ID; }
[0-9]+                      { return CONST; }

. {
    fprintf(stderr, "Lexical error at line %d: unexpected character '%s'\n", yylineno, yytext);
    return LEX_ERROR;
}

%%
