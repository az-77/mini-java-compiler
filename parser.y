%code requires {
    #include "semantic.h"
}
%{
#include <stdio.h>
#include <stdlib.h>
#include "semantic.h"
int yylex(void);
void yyerror(const char *message);
static Type declaration_type;
%}
%define parse.error detailed
%define parse.lac full
%locations
%expect 0
%union {
    char *text;
    Type type;
}
%token CLASS PUBLIC STATIC VOID INT BOOLEAN IF WHILE TRUE FALSE
%token <text> IDENT MAIN STRING INTEGER
%token LE GE EQ NE AND OR INVALID
%precedence IF_WITHOUT_ELSE
%precedence ELSE
%type <text> identifier
%type <type> type declared_id expression logical_or logical_and equality relational additive multiplicative unary primary
%destructor { free($$); } <text>
%start program
%%
program:
    CLASS identifier '{' main_method '}' { free($2); }
;
identifier:
    IDENT | MAIN | STRING
;
main_method:
    PUBLIC STATIC VOID MAIN '(' STRING '[' ']' identifier ')' '{'
    {
        enter_scope();
        declare_symbol($9, TYPE_ARGS, @9.first_line);
        free($4); $4 = NULL;
        free($6); $6 = NULL;
        free($9); $9 = NULL;
    }
    block_items '}' { leave_scope(); }
;
block:
    '{' { enter_scope(); } block_items '}' { leave_scope(); }
;
block_items:
    %empty
    | block_items block_item
;
block_item:
    declaration | statement
;
type:
    INT     { $$ = TYPE_INT; }
    | BOOLEAN { $$ = TYPE_BOOL; }
;
declaration:
    type { declaration_type = $1; } declarators ';'
;
declarators:
    declarator | declarators ',' declarator
;
declared_id:
    identifier { declare_symbol($1, declaration_type, @1.first_line); $$ = declaration_type; free($1); }
;
declarator:
    declared_id
    | declared_id '=' expression { check_initializer($1, $3, @2.first_line); }
;
statement:
    block
    | identifier '=' expression ';' { check_assignment($1, $3, @1.first_line); free($1); }
    | if_head statement %prec IF_WITHOUT_ELSE
    | if_head statement ELSE statement
    | while_head statement
    | ';'
;
if_head:
    IF '(' expression ')' { check_condition($3, "if", @1.first_line); }
;
while_head:
    WHILE '(' expression ')' { check_condition($3, "while", @1.first_line); }
;
expression: logical_or;
logical_or:
    logical_and
    | logical_or OR logical_and { $$ = check_binary($1, $3, TYPE_BOOL, TYPE_BOOL, "||", @2.first_line); }
;
logical_and:
    equality
    | logical_and AND equality { $$ = check_binary($1, $3, TYPE_BOOL, TYPE_BOOL, "&&", @2.first_line); }
;
equality:
    relational
    | equality EQ relational { $$ = check_equality($1, $3, "==", @2.first_line); }
    | equality NE relational { $$ = check_equality($1, $3, "!=", @2.first_line); }
;
relational:
    additive
    | relational '<' additive { $$ = check_binary($1, $3, TYPE_INT, TYPE_BOOL, "<", @2.first_line); }
    | relational LE additive { $$ = check_binary($1, $3, TYPE_INT, TYPE_BOOL, "<=", @2.first_line); }
    | relational '>' additive { $$ = check_binary($1, $3, TYPE_INT, TYPE_BOOL, ">", @2.first_line); }
    | relational GE additive { $$ = check_binary($1, $3, TYPE_INT, TYPE_BOOL, ">=", @2.first_line); }
;
additive:
    multiplicative
    | additive '+' multiplicative { $$ = check_binary($1, $3, TYPE_INT, TYPE_INT, "+", @2.first_line); }
    | additive '-' multiplicative { $$ = check_binary($1, $3, TYPE_INT, TYPE_INT, "-", @2.first_line); }
;
multiplicative:
    unary
    | multiplicative '*' unary { $$ = check_binary($1, $3, TYPE_INT, TYPE_INT, "*", @2.first_line); }
    | multiplicative '/' unary { $$ = check_binary($1, $3, TYPE_INT, TYPE_INT, "/", @2.first_line); }
;
unary:
    primary
    | '!' unary { $$ = check_unary($2, TYPE_BOOL, "!", @1.first_line); }
    | '-' unary { $$ = check_unary($2, TYPE_INT, "-", @1.first_line); }
    | '+' unary { $$ = check_unary($2, TYPE_INT, "+", @1.first_line); }
;
primary:
    INTEGER { $$ = TYPE_INT; free($1); }
    | TRUE { $$ = TYPE_BOOL; }
    | FALSE { $$ = TYPE_BOOL; }
    | identifier { $$ = lookup_type($1, @1.first_line); free($1); }
    | '(' expression ')' { $$ = $2; }
;
%%
void yyerror(const char *message) {
    printf("Syntax error at line %d: %s\n", yylloc.first_line, message);
}
