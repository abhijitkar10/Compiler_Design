%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* ========== SYMBOL TABLE DEFINITIONS ========== */
#define MAX_SYMBOLS 1000
#define MAX_CONSTANTS 1000
#define MAX_NAME_LENGTH 100

/* Symbol Table Entry - with qualifiers field added */
typedef struct {
    char name[MAX_NAME_LENGTH];     /* Name */
    char type[20];                  /* Type */
    char qualifiers[50];            /* Qualifiers (static, const, extern, etc.) */
    char dimensions[50];            /* Dimensions (for arrays, stores dimension count) */
    int frequency;                  /* Frequency */
    char return_type[20];           /* Return Type */
    char parameters[200];           /* Parameters Lists in Function call */
    int param_count;                /* Number of parameters (for functions) */
} SymbolTableEntry;

/* Constant Table Entry - exactly as required */
typedef struct {
    char variable_name[MAX_NAME_LENGTH]; /* Variable Name */
    int line_number;                     /* Line Number */
    char value[MAX_NAME_LENGTH];         /* Value */
    char type[20];                       /* Type */
} ConstantTableEntry;

/* Token storage for printing at end */
#define MAX_TOKENS 10000
typedef struct {
    int line_num;
    char type[20];
    char value[MAX_NAME_LENGTH];
} TokenEntry;

/* Global variables */
int line_number = 1;
int token_count = 0;
int comment_line_start = 1;
extern FILE *yyin;

/* Global arrays */
SymbolTableEntry symbol_table[MAX_SYMBOLS];
ConstantTableEntry constant_table[MAX_CONSTANTS];
TokenEntry token_list[MAX_TOKENS];
int symbol_count = 0;
int constant_count = 0;

/* Global state for tracking declarations */
char current_qualifiers[200] = "";
char current_type[50] = "";
int in_declaration = 0;

/* Function prototypes */
void print_token(char* type, char* value);
void handle_string();
void handle_char();
void init_tables();
void add_to_symbol_table(char* name, char* type, int line);
void add_to_symbol_table_with_qualifiers(char* name, char* type, char* qualifiers, int line);
void add_to_constant_table(char* value, int line, char* type);
void add_to_constant_table_with_var(char* var_name, char* value, int line, char* type);
void update_symbol_dimensions(char* name, char* dimensions);
void update_symbol_function(char* name, char* return_type, char* parameters);
void update_symbol_function_with_count(char* name, char* return_type, char* parameters, int param_count);
void set_current_qualifiers(char* qualifiers);
void set_current_type(char* type);
void clear_declaration_state();
void print_all_tokens();
void print_symbol_table();
void print_constant_table();
void print_statistics();
%}

/* Regular expression definitions */
DIGIT [0-9]
LETTER [a-zA-Z_]
IDENTIFIER {LETTER}({LETTER}|{DIGIT})*
INTEGER {DIGIT}+
FLOAT {DIGIT}*\.{DIGIT}+
EXPONENT [eE][+-]?{DIGIT}+
FLOAT_EXP ({DIGIT}*\.{DIGIT}+|{DIGIT}+\.){EXPONENT}
HEX 0[xX][0-9a-fA-F]+
OCTAL 0[0-7]+
WHITESPACE [ \t]+
NEWLINE \r?\n

/* Start conditions for comments */
%x COMMENT
%x LINE_COMMENT

%%

"auto"          { print_token("KEYWORD", yytext); set_current_qualifiers(yytext); }
"break"         { print_token("KEYWORD", yytext); }
"case"          { print_token("KEYWORD", yytext); }
"char"          { print_token("KEYWORD", yytext); set_current_type(yytext); }
"const"         { print_token("KEYWORD", yytext); 
                  if(strlen(current_qualifiers) > 0) strcat(current_qualifiers, " ");
                  strcat(current_qualifiers, yytext); }
"continue"      { print_token("KEYWORD", yytext); }
"default"       { print_token("KEYWORD", yytext); }
"do"            { print_token("KEYWORD", yytext); }
"double"        { print_token("KEYWORD", yytext); set_current_type(yytext); }
"else"          { print_token("KEYWORD", yytext); }
"enum"          { print_token("KEYWORD", yytext); set_current_type(yytext); }
"extern"        { print_token("KEYWORD", yytext); 
                  if(strlen(current_qualifiers) > 0) strcat(current_qualifiers, " ");
                  strcat(current_qualifiers, yytext); }
"float"         { print_token("KEYWORD", yytext); set_current_type(yytext); }
"for"           { print_token("KEYWORD", yytext); }
"goto"          { print_token("KEYWORD", yytext); }
"if"            { print_token("KEYWORD", yytext); }
"int"           { print_token("KEYWORD", yytext); set_current_type(yytext); }
"long"          { print_token("KEYWORD", yytext); set_current_type(yytext); }
"register"      { print_token("KEYWORD", yytext); 
                  if(strlen(current_qualifiers) > 0) strcat(current_qualifiers, " ");
                  strcat(current_qualifiers, yytext); }
"return"        { print_token("KEYWORD", yytext); }
"short"         { print_token("KEYWORD", yytext); set_current_type(yytext); }
"signed"        { print_token("KEYWORD", yytext); 
                  if(strlen(current_qualifiers) > 0) strcat(current_qualifiers, " ");
                  strcat(current_qualifiers, yytext); }
"sizeof"        { print_token("KEYWORD", yytext); }
"static"        { print_token("KEYWORD", yytext); 
                  if(strlen(current_qualifiers) > 0) strcat(current_qualifiers, " ");
                  strcat(current_qualifiers, yytext); }
"struct"        { print_token("KEYWORD", yytext); set_current_type(yytext); }
"switch"        { print_token("KEYWORD", yytext); }
"typedef"       { print_token("KEYWORD", yytext); 
                  if(strlen(current_qualifiers) > 0) strcat(current_qualifiers, " ");
                  strcat(current_qualifiers, yytext); }
"union"         { print_token("KEYWORD", yytext); set_current_type(yytext); }
"unsigned"      { print_token("KEYWORD", yytext); 
                  if(strlen(current_qualifiers) > 0) strcat(current_qualifiers, " ");
                  strcat(current_qualifiers, yytext); }
"void"          { print_token("KEYWORD", yytext); set_current_type(yytext); }
"volatile"      { print_token("KEYWORD", yytext); 
                  if(strlen(current_qualifiers) > 0) strcat(current_qualifiers, " ");
                  strcat(current_qualifiers, yytext); }
"while"         { print_token("KEYWORD", yytext); }

^{WHITESPACE}*"#"{WHITESPACE}*"include"{WHITESPACE}*[<"][^>\"\n]*[>"] {
    print_token("PREPROCESSOR", yytext);
}
^{WHITESPACE}*"#"{WHITESPACE}*"define"{WHITESPACE}+{IDENTIFIER}.*$ {
    print_token("PREPROCESSOR", yytext);
}
^{WHITESPACE}*"#"{WHITESPACE}*"ifdef"{WHITESPACE}+{IDENTIFIER} {
    print_token("PREPROCESSOR", yytext);
}
^{WHITESPACE}*"#"{WHITESPACE}*"ifndef"{WHITESPACE}+{IDENTIFIER} {
    print_token("PREPROCESSOR", yytext);
}
^{WHITESPACE}*"#"{WHITESPACE}*"endif" {
    print_token("PREPROCESSOR", yytext);
}
^{WHITESPACE}*"#"{WHITESPACE}*"else" {
    print_token("PREPROCESSOR", yytext);
}
^{WHITESPACE}*"#"{WHITESPACE}*"elif".* {
    print_token("PREPROCESSOR", yytext);
}
^{WHITESPACE}*"#"{WHITESPACE}*"undef"{WHITESPACE}+{IDENTIFIER} {
    print_token("PREPROCESSOR", yytext);
}
^{WHITESPACE}*"#"{WHITESPACE}*"pragma".* {
    print_token("PREPROCESSOR", yytext);
}

{IDENTIFIER}{WHITESPACE}*"="{WHITESPACE}*{INTEGER} {
    char var_name[MAX_NAME_LENGTH];
    char value[MAX_NAME_LENGTH];
    int i = 0, j = 0;

    while(yytext[i] != '=' && yytext[i] != ' ' && yytext[i] != '\t') {
        var_name[i] = yytext[i];
        i++;
    }
    var_name[i] = '\0';

    while(yytext[i] == ' ' || yytext[i] == '\t' || yytext[i] == '=') i++;

    while(yytext[i] >= '0' && yytext[i] <= '9') {
        value[j++] = yytext[i++];
    }
    value[j] = '\0';
    
    print_token("IDENTIFIER", var_name);
    print_token("OPERATOR", "=");
    print_token("INTEGER", value);
    
    add_to_symbol_table_with_qualifiers(var_name, "variable", current_qualifiers, line_number);
    add_to_constant_table_with_var(var_name, value, line_number, "int");
}

{IDENTIFIER}{WHITESPACE}*"="{WHITESPACE}*{FLOAT} {
    char var_name[MAX_NAME_LENGTH];
    char value[MAX_NAME_LENGTH];
    int i = 0, j = 0;

    while(yytext[i] != '=' && yytext[i] != ' ' && yytext[i] != '\t') {
        var_name[i] = yytext[i];
        i++;
    }
    var_name[i] = '\0';

    while(yytext[i] == ' ' || yytext[i] == '\t' || yytext[i] == '=') i++;

    while((yytext[i] >= '0' && yytext[i] <= '9') || yytext[i] == '.') {
        value[j++] = yytext[i++];
    }
    value[j] = '\0';
    
    print_token("IDENTIFIER", var_name);
    print_token("OPERATOR", "=");
    print_token("FLOAT", value);
    
    add_to_symbol_table_with_qualifiers(var_name, "variable", current_qualifiers, line_number);
    add_to_constant_table_with_var(var_name, value, line_number, "float");
}

("int"|"float"|"double"|"char"|"void"|"long"|"short"){WHITESPACE}+{IDENTIFIER}{WHITESPACE}*"(" {
    char return_type[20];
    char func_name[MAX_NAME_LENGTH];
    int i = 0, j = 0;

    while(yytext[i] != ' ' && yytext[i] != '\t') {
        return_type[i] = yytext[i];
        i++;
    }
    return_type[i] = '\0';

    while(yytext[i] == ' ' || yytext[i] == '\t') i++;

    while(yytext[i] != '(' && yytext[i] != ' ' && yytext[i] != '\t') {
        func_name[j++] = yytext[i++];
    }
    func_name[j] = '\0';
    
    print_token("KEYWORD", return_type);
    print_token("IDENTIFIER", func_name);
    print_token("PUNCTUATION", "(");
    
    // Use the exact parameter counting logic from your snippet
    int c, params = 0, inParam = 0;
    char param_str[200] = "";
    int param_idx = 0;
    
    while((c = input()) != ')' && c != EOF) {
        if(c == ',') {
            params++;
            if(param_idx < 199) {
                param_str[param_idx++] = ',';
                param_str[param_idx++] = ' ';
            }
        } else if(c != ' ' && c != '\n' && c != '\t') {
            inParam = 1;
            if(param_idx < 199) param_str[param_idx++] = c;
        } else if(c == ' ' || c == '\t') {
            if(param_idx < 199 && param_idx > 0 && param_str[param_idx-1] != ' ') {
                param_str[param_idx++] = ' ';
            }
        } else if(c == '\n') {
            line_number++;
        }
    }
    
    if(inParam) params++;
    param_str[param_idx] = '\0';
    
    print_token("PUNCTUATION", ")");
    
    add_to_symbol_table_with_qualifiers(func_name, "function", current_qualifiers, line_number);
    update_symbol_function_with_count(func_name, return_type, strlen(param_str) > 0 ? param_str : "void", params);
}

{IDENTIFIER}(\[({INTEGER}|{WHITESPACE})*\])+ {
    // Extract variable name (before first '[')
    char varname[MAX_NAME_LENGTH];
    int i = 0;
    while (yytext[i] && yytext[i] != '[') {
        varname[i] = yytext[i];
        i++;
    }
    varname[i] = '\0';
    
    // Count dimensions by counting '[' characters
    int dims = 0;
    for (int j = 0; yytext[j]; j++) {
        if (yytext[j] == '[') dims++;
    }
    
    // Convert dimensions count to string for storage
    char dim_str[10];
    sprintf(dim_str, "%d", dims);
    
    // Print tokens - parse the array notation
    print_token("IDENTIFIER", varname);
    
    // Parse and print each bracket pair
    i = strlen(varname); // Start after variable name
    while (yytext[i]) {
        if (yytext[i] == '[') {
            print_token("PUNCTUATION", "[");
            i++;
            char num_buf[50] = "";
            int num_idx = 0;
            
            // Extract number or empty space between brackets
            while (yytext[i] && yytext[i] != ']') {
                if (yytext[i] >= '0' && yytext[i] <= '9') {
                    num_buf[num_idx++] = yytext[i];
                }
                i++;
            }
            num_buf[num_idx] = '\0';
            
            // Print number token if there was a number
            if (strlen(num_buf) > 0) {
                print_token("INTEGER", num_buf);
            }
            
            if (yytext[i] == ']') {
                print_token("PUNCTUATION", "]");
                i++;
            }
        } else {
            i++;
        }
    }
    
    add_to_symbol_table_with_qualifiers(varname, "array", current_qualifiers, line_number);
    update_symbol_dimensions(varname, dim_str);
}

{IDENTIFIER}{WHITESPACE}*"(" {
    char name[MAX_NAME_LENGTH];
    int i = 0;

    while(yytext[i] != '(' && yytext[i] != ' ' && yytext[i] != '\t') {
        name[i] = yytext[i];
        i++;
    }
    name[i] = '\0';
    
    print_token("IDENTIFIER", name);
    print_token("PUNCTUATION", "(");
    
    // Use the exact parameter counting logic from your snippet
    int c, params = 0, inParam = 0;
    char param_str[200] = "";
    int param_idx = 0;
    
    while((c = input()) != ')' && c != EOF) {
        if(c == ',') {
            params++;
            if(param_idx < 199) {
                param_str[param_idx++] = ',';
                param_str[param_idx++] = ' ';
            }
        } else if(c != ' ' && c != '\n' && c != '\t') {
            inParam = 1;
            if(param_idx < 199) param_str[param_idx++] = c;
        } else if(c == ' ' || c == '\t') {
            if(param_idx < 199 && param_idx > 0 && param_str[param_idx-1] != ' ') {
                param_str[param_idx++] = ' ';
            }
        } else if(c == '\n') {
            line_number++;
        }
    }
    
    if(inParam) params++;
    param_str[param_idx] = '\0';
    
    // Print closing parenthesis token
    print_token("PUNCTUATION", ")");
    
    add_to_symbol_table_with_qualifiers(name, "function", current_qualifiers, line_number);
    
    update_symbol_function_with_count(name, current_type, strlen(param_str) > 0 ? param_str : "void", params);
}

{IDENTIFIER} {
    print_token("IDENTIFIER", yytext);
    add_to_symbol_table_with_qualifiers(yytext, "identifier", current_qualifiers, line_number);
}

{FLOAT_EXP} {
    print_token("FLOAT_SCIENTIFIC", yytext);
    add_to_constant_table(yytext, line_number, "float");
}
{FLOAT} {
    print_token("FLOAT", yytext);
    add_to_constant_table(yytext, line_number, "float");
}
{HEX} {
    print_token("HEX_INTEGER", yytext);
    add_to_constant_table(yytext, line_number, "int");
}
{OCTAL} {
    print_token("OCTAL_INTEGER", yytext);
    add_to_constant_table(yytext, line_number, "int");
}
{INTEGER} {
    print_token("INTEGER", yytext);
    add_to_constant_table(yytext, line_number, "int");
}

\"              { handle_string(); }

\'              { handle_char(); }

"++"            { print_token("OPERATOR", yytext); }
"--"            { print_token("OPERATOR", yytext); }
"+="            { print_token("OPERATOR", yytext); }
"-="            { print_token("OPERATOR", yytext); }
"*="            { print_token("OPERATOR", yytext); }
"/="            { print_token("OPERATOR", yytext); }
"%="            { print_token("OPERATOR", yytext); }
"&="            { print_token("OPERATOR", yytext); }
"|="            { print_token("OPERATOR", yytext); }
"^="            { print_token("OPERATOR", yytext); }
"<<="           { print_token("OPERATOR", yytext); }
">>="           { print_token("OPERATOR", yytext); }
"=="            { print_token("OPERATOR", yytext); }
"!="            { print_token("OPERATOR", yytext); }
"<="            { print_token("OPERATOR", yytext); }
">="            { print_token("OPERATOR", yytext); }
"&&"            { print_token("OPERATOR", yytext); }
"||"            { print_token("OPERATOR", yytext); }
"<<"            { print_token("OPERATOR", yytext); }
">>"            { print_token("OPERATOR", yytext); }
"->"            { print_token("OPERATOR", yytext); }
"+"             { print_token("OPERATOR", yytext); }
"-"             { print_token("OPERATOR", yytext); }
"*"             { print_token("OPERATOR", yytext); }
"/"             { print_token("OPERATOR", yytext); }
"%"             { print_token("OPERATOR", yytext); }
"="             { print_token("OPERATOR", yytext); }
"<"             { print_token("OPERATOR", yytext); }
">"             { print_token("OPERATOR", yytext); }
"&"             { print_token("OPERATOR", yytext); }
"|"             { print_token("OPERATOR", yytext); }
"^"             { print_token("OPERATOR", yytext); }
"~"             { print_token("OPERATOR", yytext); }
"!"             { print_token("OPERATOR", yytext); }
"?"             { print_token("OPERATOR", yytext); }
":"             { print_token("OPERATOR", yytext); }

"("             { print_token("PUNCTUATION", yytext); }
")"             { print_token("PUNCTUATION", yytext); }
"{"             { print_token("PUNCTUATION", yytext); }
"}"             { print_token("PUNCTUATION", yytext); }
"["             { print_token("PUNCTUATION", yytext); }
"]"             { print_token("PUNCTUATION", yytext); }
","             { print_token("PUNCTUATION", yytext); }
";"             { print_token("PUNCTUATION", yytext); clear_declaration_state(); }
"."             { print_token("PUNCTUATION", yytext); }

"//" {
    BEGIN(LINE_COMMENT);
}
<LINE_COMMENT>{
    [^\n]*      { /* ignore comment content */ }
    \n          { line_number++; BEGIN(INITIAL); }
}

"/*" {
    comment_line_start = line_number;
    BEGIN(COMMENT);
}
<COMMENT>{
    "/*" {
        /* Handle nested comments by recursive call */
        printf("Line %d: WARNING - Nested comment detected\n", line_number);
    }
    "*/"        { BEGIN(INITIAL); }
    \n          { line_number++; }
    .           { /* ignore comment content */ }
    <<EOF>> {
        printf("Line %d: ERROR - Unterminated comment starting at line %d\n", 
               line_number, comment_line_start);
        return 0;
    }
}

{WHITESPACE}    { /* ignore whitespace */ }
{NEWLINE}       { line_number++; }

{DIGIT}+{IDENTIFIER} {
    printf("Line %d: ERROR - Invalid identifier '%s' (starts with digit)\n",
           line_number, yytext);
}
{DIGIT}+\.{DIGIT}*\.+ {
    printf("Line %d: ERROR - Invalid float '%s' (multiple decimal points)\n",
           line_number, yytext);
}
.   {
    printf("Line %d: ERROR - Unrecognized character '%s'\n", line_number, yytext);
}

%%

/* ========== C FUNCTIONS ========== */

void print_token(char* type, char* value) {
    /* Store token instead of printing immediately */
    if(token_count < MAX_TOKENS) {
        token_list[token_count].line_num = line_number;
        strcpy(token_list[token_count].type, type);
        strcpy(token_list[token_count].value, value);
        token_count++;
    } else {
        printf("Warning: Token storage overflow!\n");
    }
}

void handle_string() {
    char string_buf[1000];
    int i = 0;
    int c;
    
    string_buf[i++] = '"';
    while((c = input()) != '"' && c != '\n' && c != EOF) {
        string_buf[i++] = c;
        if(c == '\\') {
            c = input();
            if(c != EOF) string_buf[i++] = c;
        }
    }
    
    if(c == '"') {
        string_buf[i++] = '"';
        string_buf[i] = '\0';
        print_token("STRING", string_buf);
        add_to_constant_table(string_buf, line_number, "string");
    } else {
        printf("Line %d: ERROR - Unterminated string literal\n", line_number);
        if(c == '\n') line_number++;
    }
}

void handle_char() {
    char char_buf[10];
    int i = 0;
    int c;
    
    char_buf[i++] = '\'';
    c = input();
    if(c == '\\') {
        char_buf[i++] = c;
        c = input();
        if(c != EOF) char_buf[i++] = c;
    } else if(c != '\'' && c != '\n' && c != EOF) {
        char_buf[i++] = c;
    }
    
    c = input();
    if(c == '\'') {
        char_buf[i++] = '\'';
        char_buf[i] = '\0';
        print_token("CHARACTER", char_buf);
        add_to_constant_table(char_buf, line_number, "char");
    } else {
        printf("Line %d: ERROR - Invalid character literal\n", line_number);
        if(c == '\n') line_number++;
        /* Put back the character if it's not newline */
        if(c != '\n' && c != EOF) {
            unput(c);
        }
    }
}

/* ========== SYMBOL TABLE FUNCTIONS ========== */

void print_all_tokens() {
    printf("\n");
    printf("========================================================\n");
    printf("                   TOKEN ANALYSIS                    \n");
    printf("========================================================\n");
    
    for(int i = 0; i < token_count; i++) {
        printf("Line %d: %-15s -> %s\n", 
               token_list[i].line_num, 
               token_list[i].type, 
               token_list[i].value);
    }
    
    printf("========================================================\n");
    printf("Total Tokens: %d\n", token_count);
}

void init_tables() {
    symbol_count = 0;
    constant_count = 0;
    token_count = 0;
    current_qualifiers[0] = '\0';
    current_type[0] = '\0';
    in_declaration = 0;
    printf("Tables initialized successfully.\n");
}

void set_current_qualifiers(char* qualifiers) {
    if(strlen(current_qualifiers) > 0) {
        strcat(current_qualifiers, " ");
    }
    strcat(current_qualifiers, qualifiers);
    in_declaration = 1;
}

void set_current_type(char* type) {
    strcpy(current_type, type);
    in_declaration = 1;
}

void clear_declaration_state() {
    current_qualifiers[0] = '\0';
    current_type[0] = '\0';
    in_declaration = 0;
}

void add_to_symbol_table(char* name, char* type, int line) {
    add_to_symbol_table_with_qualifiers(name, type, "", line);
}

void add_to_symbol_table_with_qualifiers(char* name, char* type, char* qualifiers, int line) {
    /* Check if symbol already exists */
    for(int i = 0; i < symbol_count; i++) {
        if(strcmp(symbol_table[i].name, name) == 0) {
            symbol_table[i].frequency++;
            /* Update type if it's more specific (e.g., function vs identifier) */
            if(strcmp(type, "function") == 0 || strcmp(type, "array") == 0 || strcmp(type, "variable") == 0) {
                strcpy(symbol_table[i].type, type);
            }
            /* Update qualifiers if provided */
            if(strlen(qualifiers) > 0) {
                strcpy(symbol_table[i].qualifiers, qualifiers);
            }
            return;
        }
    }
    
    /* Add new symbol */
    if(symbol_count < MAX_SYMBOLS) {
        strcpy(symbol_table[symbol_count].name, name);
        strcpy(symbol_table[symbol_count].type, type);
        strcpy(symbol_table[symbol_count].qualifiers, (strlen(qualifiers) > 0) ? qualifiers : "-");
        strcpy(symbol_table[symbol_count].dimensions, "-");
        symbol_table[symbol_count].frequency = 1;
        strcpy(symbol_table[symbol_count].return_type, "-");
        strcpy(symbol_table[symbol_count].parameters, "-");
        symbol_table[symbol_count].param_count = 0;
        symbol_count++;
    } else {
        printf("Warning: Symbol table overflow!\n");
    }
}

void update_symbol_dimensions(char* name, char* dimensions) {
    for(int i = 0; i < symbol_count; i++) {
        if(strcmp(symbol_table[i].name, name) == 0) {
            strcpy(symbol_table[i].dimensions, dimensions);
            return;
        }
    }
}

void update_symbol_function(char* name, char* return_type, char* parameters) {
    update_symbol_function_with_count(name, return_type, parameters, 0);
}

void update_symbol_function_with_count(char* name, char* return_type, char* parameters, int param_count) {
    for(int i = 0; i < symbol_count; i++) {
        if(strcmp(symbol_table[i].name, name) == 0) {
            strcpy(symbol_table[i].return_type, return_type);
            strcpy(symbol_table[i].parameters, parameters);
            symbol_table[i].param_count = param_count;
            return;
        }
    }
}

void add_to_constant_table(char* value, int line, char* type) {
    /* For constants without variable names, use "-" or "literal" */
    add_to_constant_table_with_var("-", value, line, type);
}

void add_to_constant_table_with_var(char* var_name, char* value, int line, char* type) {
    /* Check for duplicates based on variable name and value */
    for(int i = 0; i < constant_count; i++) {
        if(strcmp(constant_table[i].variable_name, var_name) == 0 && 
           strcmp(constant_table[i].value, value) == 0) {
            return; /* Don't add duplicates */
        }
    }
    
    /* Add new constant */
    if(constant_count < MAX_CONSTANTS) {
        strcpy(constant_table[constant_count].variable_name, var_name);
        constant_table[constant_count].line_number = line;
        strcpy(constant_table[constant_count].value, value);
        strcpy(constant_table[constant_count].type, type);
        constant_count++;
    } else {
        printf("Warning: Constant table overflow!\n");
    }
}

void print_symbol_table() {
    printf("\n");
    printf("========================================================\n");
    printf("                    SYMBOL TABLE                     \n");
    printf("========================================================\n");
    printf("%-30s %-10s %-15s %-12s %-9s %-12s %-8s %-15s\n",
           "Name", "Type", "Qualifiers", "Dimensions", "Frequency", "Return Type", "Params", "Parameters");
    printf("--------------------------------------------------------------------------------------------\n");
    
    for(int i = 0; i < symbol_count; i++) {
        printf("%-30s %-10s %-15s %-12s %-9d %-12s %-8d %-15s\n",
               symbol_table[i].name,
               symbol_table[i].type,
               symbol_table[i].qualifiers,
               symbol_table[i].dimensions,
               symbol_table[i].frequency,
               symbol_table[i].return_type,
               symbol_table[i].param_count,
               symbol_table[i].parameters);
    }
    printf("========================================================\n");
    printf("Total Symbols: %d\n", symbol_count);
}

void print_constant_table() {
    printf("\n");
    printf("========================================================\n");
    printf("                   CONSTANT TABLE                    \n");
    printf("========================================================\n");
    printf("%-20s %-12s %-15s %-10s\n",
           "Variable Name", "Line Number", "Value", "Type");
    printf("--------------------------------------------------------\n");
    
    for(int i = 0; i < constant_count; i++) {
        printf("%-20s %-12d %-15s %-10s\n",
               constant_table[i].variable_name,
               constant_table[i].line_number,
               constant_table[i].value,
               constant_table[i].type);
    }
    printf("========================================================\n");
    printf("Total Constants: %d\n", constant_count);
}

void print_statistics() {
    printf("\n");
    printf("========================================================\n");
    printf("                     STATISTICS                      \n");
    printf("========================================================\n");
    printf("Total lines processed: %d\n", line_number - 1); /* Subtract 1 for accurate count */
    printf("Total tokens found: %d\n", token_count);
    printf("Total unique symbols: %d\n", symbol_count);
    printf("Total unique constants: %d\n", constant_count);
    
    /* Count different types of symbols */
    int functions = 0, variables = 0, arrays = 0, identifiers = 0;
    for(int i = 0; i < symbol_count; i++) {
        if(strcmp(symbol_table[i].type, "function") == 0) functions++;
        else if(strcmp(symbol_table[i].type, "variable") == 0) variables++;
        else if(strcmp(symbol_table[i].type, "array") == 0) arrays++;
        else if(strcmp(symbol_table[i].type, "identifier") == 0) identifiers++;
    }
    
    printf("Functions: %d\n", functions);
    printf("Variables: %d\n", variables);
    printf("Arrays: %d\n", arrays);
    printf("Other Identifiers: %d\n", identifiers);
    printf("========================================================\n");
}

int yywrap() {
    return 1;
}

/* ========== MAIN FUNCTION ========== */

int main(int argc, char *argv[]) {
    FILE *input_file = NULL;
    
    /* Initialize tables */
    init_tables();
    
    printf("========================================================\n");
    printf("         C LANGUAGE LEXICAL ANALYZER - PHASE 1        \n");
    printf("========================================================\n");
    
    /* Handle command line arguments */
    if(argc > 1) {
        input_file = fopen(argv[1], "r");
        if(!input_file) {
            printf("Error: Cannot open file '%s'\n", argv[1]);
            printf("Usage: %s [input_file.c]\n", argv[0]);
            return 1;
        }
        yyin = input_file;
        printf("Reading from file: %s\n", argv[1]);
    } else {
        printf("Reading from standard input (type C code, Ctrl+D to end):\n");
    }
    
    printf("Processing input...\n");
    
    /* Run lexical analysis */
    yylex();
    
    /* Print all results at the very end */
    printf("\n========================================================\n");
    printf("              LEXICAL ANALYSIS COMPLETE               \n");
    printf("========================================================\n");
    
    print_all_tokens();
    print_symbol_table();
    print_constant_table();
    print_statistics();
    
    /* Cleanup */
    if(input_file) {
        fclose(input_file);
    }
    
    printf("\nLexical analysis completed successfully.\n");
    return 0;
}