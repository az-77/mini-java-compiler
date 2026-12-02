#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"
#include "semantic.h"
extern FILE *yyin;
extern char *yytext;
extern int yylineno, lexical_errors;
int yylex(void);
int yylex_destroy(void);
void yyrestart(FILE *input);

static int has_text(int t) { return t == IDENT || t == MAIN || t == STRING || t == INTEGER; }
static const char *category(int t) {
    switch (t) {
        case CLASS: case PUBLIC: case STATIC: case VOID: case INT: case BOOLEAN:
        case IF: case ELSE: case WHILE: return "Keyword";
        case IDENT: case MAIN: case STRING: return "Identifier";
        case INTEGER: return "Integer literal";
        case TRUE: case FALSE: return "Boolean literal";
        case LE: case GE: case EQ: case NE: case AND: case OR:
        case '+': case '-': case '*': case '/': case '<': case '>': case '=': case '!': return "Operator";
        case '{': case '}': case '(': case ')': case '[': case ']': case ';': case ',': return "Delimiter";
        default: return "Invalid";
    }
}
int main(int argc, char **argv) {
    int tokens_only = 0, quiet = 0;
    const char *path = NULL;
    if (argc == 2) path = argv[1];
    else if (argc == 3 && !strcmp(argv[1], "--tokens")) { tokens_only = 1; path = argv[2]; }
    else if (argc == 3 && !strcmp(argv[1], "--check")) { quiet = 1; path = argv[2]; }
    else { fprintf(stderr, "Usage: %s [--tokens|--check] source.java\n", argv[0]); return 2; }
    FILE *input = fopen(path, "r");
    if (!input) { perror(path); return 2; }
    printf("Input: %s\n", path);
    yyin = input;
    if (!quiet) {
        puts("\nTOKEN LIST");
        printf("%-18s %-25s %s\n", "Category", "Lexeme", "Line");
    }
    int t;
    while ((t = yylex()) != 0) {
        if (!quiet) printf("%-18s %-25s %d\n", category(t), yytext, yylloc.first_line);
        if (has_text(t)) { free(yylval.text); yylval.text = NULL; }
    }
    int status = 0;
    if (lexical_errors) { printf("Lexical analysis: FAIL (%d errors)\n", lexical_errors); status = 1; }
    else {
        puts("Lexical analysis: PASS");
        if (!tokens_only) {
            rewind(input); yyrestart(input); yylineno = 1;
            int parsed = yyparse();
            if (parsed) { puts("Syntax analysis: FAIL"); status = 1; }
            else { puts("Syntax analysis: PASS"); status = semantic_report(); }
        }
    }
    semantic_cleanup(); yylex_destroy(); fclose(input);
    if (!tokens_only) puts(status ? "Result: REJECTED" : "Result: ACCEPTED");
    return status;
}
