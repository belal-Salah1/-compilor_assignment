/****************************************************/
/* File: TINY.flex                                  */
/* Lex specification for C-Minus                    */
/* Modified for the C-Minus scanner project         */
/* Course: CS.411 Compiler Design (MUST)            */
/* Date: November 2026                              */
/* Team:                                            */
/*   Belal Salah Mowaad (200047818)                 */
/*   Mohamed Ahmed (200042798)                      */
/*   Alaa Elzarif (200030800)                       */
/*   Muhammad Ahmed Muhammad (200039170)            */
/*   Omar Abdulhamed (200040393)                    */
/****************************************************/

/* How it works: flex turns this file into lex.yy.c. */
/* main() opens the .cm file, then calls getToken()   */
/* until the end of the file. Each token is written   */
/* to result.txt as "line: token".                    */

%{
#include "globals.h" /* token types and shared variables */
#include "util.h"    /* printToken() declaration */
#include "scan.h"    /* MAXTOKENLEN and getToken() declaration */
#include "util.c"    /* printToken() code, built into the same program */

/* The text of the current token, cut to MAXTOKENLEN characters. */
char tokenString[MAXTOKENLEN+1];

/* Set to 1 when the file ends inside a comment. */
static int unclosedComment = 0;
/* Line where the last comment started, used in the error message. */
static int commentStartLine = 0;
%}

    /* Named patterns used in the rules below. */
digit       [0-9]
number      {digit}+
letter      [a-zA-Z]
identifier  {letter}+
newline     \n
whitespace  [ \t\r\f\v]+

    /* COMMENT is a separate scanner state used inside comments. */
%x COMMENT
    /* Stop at the end of the input file; there is no next file. */
%option noyywrap

%%

    /* Reserved words. They come before {identifier}, so "if" is */
    /* a reserved word and not an ID.                            */
"else"          {return ELSE;}
"if"            {return IF;}
"int"           {return INT;}
"return"        {return RETURN;}
"void"          {return VOID;}
"while"         {return WHILE;}

    /* Relational operators and assignment. Two-character         */
    /* operators are listed first; flex also prefers the longest  */
    /* match, so "<=" is one token, not "<" then "=".             */
"<="            {return LTE;}
">="            {return GTE;}
"=="            {return EQ;}
"!="            {return NEQ;}
"<"             {return LT;}
">"             {return GT;}
"="             {return ASSIGN;}

    /* Arithmetic operators. */
"+"             {return PLUS;}
"-"             {return MINUS;}
"*"             {return TIMES;}
"/"             {return OVER;}

    /* Brackets and punctuation. */
"("             {return LPAREN;}
")"             {return RPAREN;}
"["             {return LBRACKET;}
"]"             {return RBRACKET;}
"{"             {return LBRACE;}
"}"             {return RBRACE;}
";"             {return SEMI;}
","             {return COMMA;}

    /* Comments. Slash-star switches to the COMMENT state, which  */
    /* skips everything until the closing star-slash. Newlines are*/
    /* still counted so line numbers stay correct.                */
"/*"            {commentStartLine = lineno; BEGIN(COMMENT);}
<COMMENT>"*/"   {BEGIN(INITIAL);}
<COMMENT>\n     {lineno++;}
<COMMENT>.      {/* skip comment text */}
    /* The file ended before the comment was closed: report one ERROR. */
<COMMENT><<EOF>> {
                    BEGIN(INITIAL);
                    unclosedComment = 1;
                    return ERROR;
                }

    /* Numbers (digits only) and identifiers (letters only). */
{number}        {return NUM;}
{identifier}    {return ID;}

    /* Count lines, and skip spaces, tabs and other whitespace. */
{newline}       {lineno++;}
{whitespace}    {/* skip whitespace */}

    /* End of the input file. */
<<EOF>>         {return ENDFILE;}

    /* Any other character is not part of C-Minus. */
.               {return ERROR;}

%%

/* getToken reads the next token, saves its text in   */
/* tokenString, writes it to result.txt and returns it. */
TokenType getToken(void)
{
    TokenType currentToken;

    currentToken = yylex(); /* run the rules above to find the next token */

    /* For an unclosed comment, store an error message instead of the text. */
    if(unclosedComment)
    {
        snprintf(tokenString, MAXTOKENLEN + 1,
                 "Unclosed comment (opened line %d)", commentStartLine);
        unclosedComment = 0;
    }
    else
        snprintf(tokenString, MAXTOKENLEN + 1, "%s", yytext); /* copy at most MAXTOKENLEN characters */

    /* Write "line: token" to result.txt. */
    fprintf(listing, "\t%d: ", lineno);
    printToken(currentToken, tokenString);

    return currentToken;
}

/* main takes a .cm file name, scans the whole file, */
/* and writes the token list to result.txt.          */
int main(int argc, char *argv[])
{
    TokenType currentToken;

    /* Exactly one argument is needed: the input file. */
    if(argc != 2)
    {
        fprintf(stderr, "Usage: %s <file.cm>\n", argv[0]);
        return EXIT_FAILURE;
    }

    /* yyin is the file flex reads from. */
    yyin = fopen(argv[1], "r");

    if(yyin == NULL)
    {
        perror("Error opening input file");
        return EXIT_FAILURE;
    }

    /* listing is the output file for the token list. */
    listing = fopen("result.txt", "w");

    if(listing == NULL)
    {
        perror("Error creating result file");
        fclose(yyin);
        return EXIT_FAILURE;
    }

    lineno = 1; /* the first line of the file is line 1 */

    printf("C-Minus Lexical Analyzer\n");

    /* Read tokens one by one until the end of the file. */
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
