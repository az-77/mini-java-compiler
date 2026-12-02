%option noyywrap nounput noinput nodefault yylineno
%x COMMENT
%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"
int lexical_errors = 0;
static int comment_line;
#define YY_USER_ACTION yylloc.first_line = yylloc.last_line = yylineno; yylloc.first_column = yylloc.last_column = 1;
static int text_token(int token, const char *text) {
    yylval.text = strdup(text);
    if (!yylval.text) { fputs("Out of memory\n", stderr); exit(2); }
    return token;
}
%}
ID [A-Za-z_$][A-Za-z0-9_$]*
NUM [0-9]+
%%
[ \t\r\n\f]+        { /* Ignore whitespace. */ }
"//"[^\n]*           { /* Ignore single-line comments. */ }
"/*"                 { comment_line = yylineno; BEGIN(COMMENT); }
<COMMENT>"*"+"/"    { BEGIN(INITIAL); }
<COMMENT>[^*\n]+    { /* Ignore comment content. */ }
<COMMENT>"*"+       { /* Ignore stars. */ }
<COMMENT>\n         { /* Line count is maintained by Flex. */ }
<COMMENT><<EOF>>   { printf("Lexical error at line %d: Unterminated multiline comment\n", comment_line); ++lexical_errors; BEGIN(INITIAL); return 0; }
"class"              { return CLASS; }
"public"             { return PUBLIC; }
"static"             { return STATIC; }
"void"               { return VOID; }
"main"               { return text_token(MAIN, yytext); }
"String"             { return text_token(STRING, yytext); }
"int"                { return INT; }
"boolean"            { return BOOLEAN; }
"if"                 { return IF; }
"else"               { return ELSE; }
"while"              { return WHILE; }
"true"               { return TRUE; }
"false"              { return FALSE; }
"<="                 { return LE; }
">="                 { return GE; }
"=="                 { return EQ; }
"!="                 { return NE; }
"&&"                 { return AND; }
"||"                 { return OR; }
[+*/<>=!-]           { return (unsigned char)yytext[0]; }
[{}()\[\];,]        { return (unsigned char)yytext[0]; }
{NUM}                { return text_token(INTEGER, yytext); }
{ID}                 { return text_token(IDENT, yytext); }
.                    { printf("Lexical error at line %d: Invalid character '%s'\n", yylineno, yytext); ++lexical_errors; return INVALID; }
<<EOF>>              { yylloc.first_line = yylloc.last_line = yylineno; return 0; }
%%
