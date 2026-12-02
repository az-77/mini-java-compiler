#include "semantic.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>

typedef struct Symbol {
    char *name;
    Type type;
    int depth, scope, line, active;
    struct Symbol *next;
} Symbol;
typedef struct Diagnostic {
    char *message;
    int line;
    struct Diagnostic *next;
} Diagnostic;
typedef struct Scope {
    int id;
    struct Scope *parent;
} Scope;
static Symbol *symbols, *last_symbol;
static Diagnostic *errors, *last_error;
static Scope *scope;
static int depth, next_scope, error_count;

static void *checked_alloc(size_t n) {
    void *p = malloc(n);
    if (!p) { fputs("Out of memory\n", stderr); exit(2); }
    return p;
}
static char *copy_text(const char *s) {
    char *p = checked_alloc(strlen(s) + 1);
    return strcpy(p, s);
}
static const char *type_name(Type t) {
    switch (t) {
        case TYPE_INT: return "int";
        case TYPE_BOOL: return "boolean";
        case TYPE_ARGS: return "String[]";
        default: return "error";
    }
}
static void error(int line, const char *fmt, ...) {
    va_list args, copy;
    va_start(args, fmt);
    va_copy(copy, args);
    int length = vsnprintf(NULL, 0, fmt, copy);
    va_end(copy);
    if (length < 0) { va_end(args); exit(2); }
    Diagnostic *d = checked_alloc(sizeof *d);
    d->message = checked_alloc((size_t)length + 1);
    vsnprintf(d->message, (size_t)length + 1, fmt, args);
    va_end(args);
    d->line = line; d->next = NULL;
    if (last_error) last_error->next = d; else errors = d;
    last_error = d; ++error_count;
}
void enter_scope(void) {
    Scope *s = checked_alloc(sizeof *s);
    s->id = ++next_scope; s->parent = scope; scope = s; ++depth;
}
void leave_scope(void) {
    if (!scope) return;
    for (Symbol *s = symbols; s; s = s->next)
        if (s->scope == scope->id) s->active = 0;
    Scope *old = scope; scope = scope->parent; free(old); --depth;
}
static Symbol *find_active(const char *name) {
    for (Symbol *s = symbols; s; s = s->next)
        if (s->active && strcmp(s->name, name) == 0) return s;
    return NULL;
}
void declare_symbol(const char *name, Type type, int line) {
    if (find_active(name)) {
        error(line, "Duplicate or overlapping declaration of '%s'", name);
        return;
    }
    Symbol *s = checked_alloc(sizeof *s);
    *s = (Symbol){copy_text(name), type, depth, scope->id, line, 1, NULL};
    if (last_symbol) last_symbol->next = s; else symbols = s;
    last_symbol = s;
}
Type lookup_type(const char *name, int line) {
    Symbol *s = find_active(name);
    if (!s) { error(line, "Undeclared variable '%s'", name); return TYPE_ERROR; }
    if (s->type == TYPE_ARGS) {
        error(line, "Array expressions are outside the supported subset ('%s')", name);
        return TYPE_ERROR;
    }
    return s->type;
}
void check_assignment(const char *name, Type value, int line) {
    Type target = lookup_type(name, line);
    if (target != TYPE_ERROR && value != TYPE_ERROR && target != value)
        error(line, "Incompatible assignment to '%s': expected %s, got %s", name, type_name(target), type_name(value));
}
void check_initializer(Type target, Type value, int line) {
    if (target != TYPE_ERROR && value != TYPE_ERROR && target != value)
        error(line, "Incompatible initialization: expected %s, got %s", type_name(target), type_name(value));
}
Type check_binary(Type l, Type r, Type required, Type result, const char *op, int line) {
    if (l == TYPE_ERROR || r == TYPE_ERROR) return TYPE_ERROR;
    if (l != required || r != required) {
        error(line, "Operator '%s' requires %s operands (got %s and %s)", op, type_name(required), type_name(l), type_name(r));
        return TYPE_ERROR;
    }
    return result;
}
Type check_equality(Type l, Type r, const char *op, int line) {
    if (l == TYPE_ERROR || r == TYPE_ERROR) return TYPE_ERROR;
    if (l != r) { error(line, "Operator '%s' requires matching operand types", op); return TYPE_ERROR; }
    return TYPE_BOOL;
}
Type check_unary(Type value, Type required, const char *op, int line) {
    if (value == TYPE_ERROR) return TYPE_ERROR;
    if (value != required) { error(line, "Operator '%s' requires a %s operand", op, type_name(required)); return TYPE_ERROR; }
    return required;
}
void check_condition(Type value, const char *statement, int line) {
    if (value != TYPE_ERROR && value != TYPE_BOOL)
        error(line, "%s condition must be boolean (got %s)", statement, type_name(value));
}
int semantic_report(void) {
    puts("\nSYMBOL TABLE (all accepted declarations)");
    printf("%-20s %-12s %-8s %-8s %s\n", "Name", "Type", "Scope", "Depth", "Line");
    for (Symbol *s = symbols; s; s = s->next)
        printf("%-20s %-12s %-8d %-8d %d\n", s->name, type_name(s->type), s->scope, s->depth, s->line);
    for (Diagnostic *d = errors; d; d = d->next)
        printf("Semantic error at line %d: %s\n", d->line, d->message);
    if (error_count) printf("Semantic analysis: FAIL (%d errors)\n", error_count);
    else puts("Semantic analysis: PASS");
    return error_count != 0;
}
void semantic_cleanup(void) {
    while (scope) leave_scope();
    while (symbols) { Symbol *next = symbols->next; free(symbols->name); free(symbols); symbols = next; }
    while (errors) { Diagnostic *next = errors->next; free(errors->message); free(errors); errors = next; }
    last_symbol = NULL; last_error = NULL; depth = next_scope = error_count = 0;
}
