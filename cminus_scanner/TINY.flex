/****************************************************/
/* File: TINY.flex                                  */
/* Lex specification for C-Minus                    */
/****************************************************/

%{
#include "globals.h"
#include "util.h"
#include "scan.h"
#include "util.c"

char tokenString[MAXTOKENLEN+1];
%}

digit       [0-9]
number      {digit}+
letter      [a-zA-Z]
identifier  {letter}+
newline     \n
whitespace  [ \t\r\f\v]+

%option noyywrap

%%

"else"          {return ELSE;}
"if"            {return IF;}
"int"           {return INT;}
"return"        {return RETURN;}
"void"          {return VOID;}
"while"         {return WHILE;}

"<="            {return LTE;}
">="            {return GTE;}
"=="            {return EQ;}
"!="            {return NEQ;}
"<"             {return LT;}
">"             {return GT;}
"="             {return ASSIGN;}

"+"             {return PLUS;}
"-"             {return MINUS;}
"*"             {return TIMES;}
"/"             {return OVER;}

"("             {return LPAREN;}
")"             {return RPAREN;}
"["             {return LBRACKET;}
"]"             {return RBRACKET;}
"{"             {return LBRACE;}
"}"             {return RBRACE;}
";"             {return SEMI;}
","             {return COMMA;}

"/*"([^*]|\*+[^*/])*\*+"/" {
                    int i;
                    for(i = 0; i < yyleng; i++)
                        if(yytext[i] == '\n')
                            lineno++;
                }

{number}        {return NUM;}
{identifier}    {return ID;}

{newline}       {lineno++;}
{whitespace}    {/* skip whitespace */}

.               {return ERROR;}

%%

TokenType getToken(void)
{
    TokenType currentToken;

    currentToken = yylex();

    snprintf(tokenString, MAXTOKENLEN + 1, "%s", yytext);

    fprintf(listing, "\t%d: ", lineno);
    printToken(currentToken, tokenString);

    return currentToken;
}

int main(int argc, char *argv[])
{
    TokenType currentToken;

    if(argc != 2)
    {
        fprintf(stderr, "Usage: %s <file.cm>\n", argv[0]);
        return EXIT_FAILURE;
    }

    yyin = fopen(argv[1], "r");

    if(yyin == NULL)
    {
        perror("Error opening input file");
        return EXIT_FAILURE;
    }

    listing = fopen("result.txt", "w");

    if(listing == NULL)
    {
        perror("Error creating result file");
        fclose(yyin);
        return EXIT_FAILURE;
    }

    lineno = 1;

    printf("C-Minus Lexical Analyzer\n");

    do
    {
        currentToken = getToken();

        if(currentToken != ENDFILE)
            printf("A new token has been detected...\n");

    } while(currentToken != ENDFILE);

    fclose(yyin);
    fclose(listing);

    printf("Scanning completed. Check result.txt\n");

    return EXIT_SUCCESS;
}