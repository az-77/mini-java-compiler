#ifndef SEMANTIC_H
#define SEMANTIC_H

typedef enum { TYPE_ERROR, TYPE_INT, TYPE_BOOL, TYPE_ARGS } Type;
void enter_scope(void);
void leave_scope(void);
void declare_symbol(const char *name, Type type, int line);
Type lookup_type(const char *name, int line);
void check_assignment(const char *name, Type value, int line);
void check_initializer(Type target, Type value, int line);
Type check_binary(Type left, Type right, Type required, Type result, const char *op, int line);
Type check_equality(Type left, Type right, const char *op, int line);
Type check_unary(Type value, Type required, const char *op, int line);
void check_condition(Type value, const char *statement, int line);
int semantic_report(void);
void semantic_cleanup(void);
#endif
