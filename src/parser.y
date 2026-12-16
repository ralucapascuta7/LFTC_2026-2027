%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern FILE *yyin;
extern int yylineno;
extern char *yytext;
int flex_lex(void);

static FILE *pif_fp = NULL;
static int pif_line = 0;
static char last_pif_tok[64] = "";

#define MAX_PRODS 8192
static int prods[MAX_PRODS];
static int prod_count = 0;

static void record_prod(int id, const char *rule) {
    printf("(%d) %s\n", id, rule);
    if (prod_count < MAX_PRODS) {
        prods[prod_count++] = id;
    }
}

static int token_from_pif_str(const char *s) {
    struct { const char *name; int tok; } table[] = {
        {"when", WHEN}, {"as", AS}, {"emit", EMIT}, {"if", IF}, {"else", ELSE},
        {"for", FOR}, {"in", IN}, {"read", READ}, {"show", SHOW}, {"lamp", LAMP},
        {"brightness", BRIGHTNESS}, {"color", COLOR}, {"and", AND}, {"or", OR},
        {"end", END}, {"==", EQ}, {"!=", NEQ}, {"<=", LE}, {">=", GE},
        {"+", PLUS}, {"-", MINUS}, {"*", MUL}, {"/", DIV}, {"=", ASSIGN},
        {"<", LT}, {">", GT}, {":", COLON}, {",", COMMA}, {"[", LBRACKET},
        {"]", RBRACKET}, {"(", LPAREN}, {")", RPAREN}, {"id", ID}, {"const", CONST}
    };
    int n = (int)(sizeof(table) / sizeof(table[0]));
    for (int i = 0; i < n; i++) {
        if (strcmp(s, table[i].name) == 0) {
            return table[i].tok;
        }
    }
    return LEX_ERROR;
}

static int next_pif_token(void) {
    char line[256];
    char tok[64];
    while (fgets(line, sizeof(line), pif_fp) != NULL) {
        pif_line++;
        if (sscanf(line, "%63s", tok) != 1) {
            continue;
        }
        /* Skip the PIF header line: "TOKEN       ST POSITION (bucket, index)" */
        if (pif_line == 1 && strcmp(tok, "TOKEN") == 0) {
            continue;
        }
        snprintf(last_pif_tok, sizeof(last_pif_tok), "%s", tok);
        int code = token_from_pif_str(tok);
        if (code == LEX_ERROR) {
            fprintf(stderr, "Unknown token in PIF at line %d: '%s'\n", pif_line, tok);
        }
        return code;
    }
    return 0; /* EOF */
}

int yylex(void) {
    if (pif_fp != NULL) {
        return next_pif_token();
    }
    return flex_lex();
}

void yyerror(const char *s) {
    if (pif_fp != NULL) {
        fprintf(stderr, "Syntax error at PIF line %d near '%s': %s\n",
                pif_line, last_pif_tok, s);
    } else {
        fprintf(stderr, "Syntax error at line %d near '%s': %s\n",
                yylineno, yytext, s);
    }
}
%}

%token WHEN AS EMIT IF ELSE FOR IN READ SHOW LAMP BRIGHTNESS COLOR AND OR END
%token EQ NEQ LE GE PLUS MINUS MUL DIV ASSIGN LT GT COLON COMMA LBRACKET RBRACKET LPAREN RPAREN
%token ID CONST LEX_ERROR

%%

program
    : stmt_list                         { record_prod(1, "program -> stmt_list"); }
    ;

stmt_list
    : statement                         { record_prod(2, "stmt_list -> statement"); }
    | stmt_list statement               { record_prod(3, "stmt_list -> stmt_list statement"); }
    ;

statement
    : event_handler                     { record_prod(4, "statement -> event_handler"); }
    | emit_call                         { record_prod(5, "statement -> emit_call"); }
    | assignment                        { record_prod(6, "statement -> assignment"); }
    | if_statement                      { record_prod(7, "statement -> if_statement"); }
    | for_loop                          { record_prod(8, "statement -> for_loop"); }
    | read_operation                    { record_prod(9, "statement -> read_operation"); }
    | show_operation                    { record_prod(10, "statement -> show_operation"); }
    | lamp_command                      { record_prod(11, "statement -> lamp_command"); }
    ;

event_handler
    : WHEN ID AS ID COLON stmt_list END { record_prod(12, "event_handler -> when id as id : stmt_list end"); }
    ;

emit_call
    : EMIT ID expression                { record_prod(13, "emit_call -> emit id expression"); }
    ;

assignment
    : variable ASSIGN expression        { record_prod(14, "assignment -> variable = expression"); }
    ;

if_statement
    : IF expression COLON stmt_list END
      { record_prod(15, "if_statement -> if expression : stmt_list end"); }
    | IF expression COLON stmt_list ELSE COLON stmt_list END
      { record_prod(16, "if_statement -> if expression : stmt_list else : stmt_list end"); }
    ;

for_loop
    : FOR ID IN ID COLON stmt_list END  { record_prod(17, "for_loop -> for id in id : stmt_list end"); }
    ;

read_operation
    : READ variable                     { record_prod(18, "read_operation -> read variable"); }
    ;

show_operation
    : SHOW expression                   { record_prod(19, "show_operation -> show expression"); }
    ;

lamp_command
    : LAMP lamp_property expression     { record_prod(20, "lamp_command -> lamp lamp_property expression"); }
    ;

lamp_property
    : BRIGHTNESS                        { record_prod(21, "lamp_property -> brightness"); }
    | COLOR                             { record_prod(22, "lamp_property -> color"); }
    ;

expression
    : or_expr                           { record_prod(23, "expression -> or_expr"); }
    ;

or_expr
    : or_expr OR and_expr               { record_prod(24, "or_expr -> or_expr or and_expr"); }
    | and_expr                          { record_prod(25, "or_expr -> and_expr"); }
    ;

and_expr
    : and_expr AND rel_expr             { record_prod(26, "and_expr -> and_expr and rel_expr"); }
    | rel_expr                          { record_prod(27, "and_expr -> rel_expr"); }
    ;

rel_expr
    : arith_expr rel_op arith_expr      { record_prod(28, "rel_expr -> arith_expr rel_op arith_expr"); }
    | arith_expr                        { record_prod(29, "rel_expr -> arith_expr"); }
    ;

rel_op
    : EQ                                { record_prod(30, "rel_op -> =="); }
    | NEQ                               { record_prod(31, "rel_op -> !="); }
    | LT                                { record_prod(32, "rel_op -> <"); }
    | GT                                { record_prod(33, "rel_op -> >"); }
    | LE                                { record_prod(34, "rel_op -> <="); }
    | GE                                { record_prod(35, "rel_op -> >="); }
    ;

arith_expr
    : arith_expr PLUS term              { record_prod(36, "arith_expr -> arith_expr + term"); }
    | arith_expr MINUS term             { record_prod(37, "arith_expr -> arith_expr - term"); }
    | term                              { record_prod(38, "arith_expr -> term"); }
    ;

term
    : term MUL factor                   { record_prod(39, "term -> term * factor"); }
    | term DIV factor                   { record_prod(40, "term -> term / factor"); }
    | factor                            { record_prod(41, "term -> factor"); }
    ;

factor
    : LPAREN expression RPAREN          { record_prod(42, "factor -> ( expression )"); }
    | list                              { record_prod(43, "factor -> list"); }
    | variable                          { record_prod(44, "factor -> variable"); }
    | CONST                             { record_prod(45, "factor -> const"); }
    ;

list
    : LBRACKET arg_list RBRACKET        { record_prod(46, "list -> [ arg_list ]"); }
    ;

arg_list
    : arg_seq                           { record_prod(47, "arg_list -> arg_seq"); }
    | /* empty */                       { record_prod(48, "arg_list -> epsilon"); }
    ;

arg_seq
    : arg_seq COMMA expression          { record_prod(49, "arg_seq -> arg_seq , expression"); }
    | expression                        { record_prod(50, "arg_seq -> expression"); }
    ;

variable
    : ID                                { record_prod(51, "variable -> id"); }
    | ID LBRACKET expression RBRACKET   { record_prod(52, "variable -> id [ expression ]"); }
    ;

%%

int main(int argc, char **argv) {
    if (argc == 3 && strcmp(argv[1], "--pif") == 0) {
        pif_fp = fopen(argv[2], "r");
        if (!pif_fp) {
            perror(argv[2]);
            return 1;
        }
    } else if (argc == 2) {
        yyin = fopen(argv[1], "r");
        if (!yyin) {
            perror(argv[1]);
            return 1;
        }
    } else {
        fprintf(stderr, "Usage:\n  %s <source.aq>\n  %s --pif <file_PIF.out>\n", argv[0], argv[0]);
        return 1;
    }

    int status = yyparse();
    if (pif_fp) fclose(pif_fp);
    if (yyin) fclose(yyin);

    if (status == 0) {
        printf("\nParsing succeeded!\nString of productions: ");
        for (int i = 0; i < prod_count; i++) {
            printf("%d%s", prods[i], (i + 1 < prod_count) ? " " : "\n");
        }
    }
    return status;
}
