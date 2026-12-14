/****************************************************/
/* File: globals.h                                  */
/* Global types and vars for C-Minus compiler       */
/* must come before other include files             */
/* Compiler Construction: Principles and Practice   */
/* Kenneth C. Louden                                */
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

/* Include guard: stops this file from being included twice. */
#ifndef _GLOBALS_H_
#define _GLOBALS_H_

#include <stdio.h>   /* File handling and printing, like printf, fprintf and fopen. */
#include <stdlib.h>  /* General utilities, like malloc and exit. */
#include <ctype.h>   /* Checking letters and digits, like isdigit and isalpha. */
#include <string.h>  /* Working with strings, like strlen and strcpy. */

/* C has no true/false, so define them as 1 and 0. */
#ifndef FALSE
#define FALSE 0
#endif

#ifndef TRUE
#define TRUE 1
#endif

/* MAXRESERVED = the number of reserved words */
#define MAXRESERVED 6

/* TokenType lists every kind of token the scanner can return. */
typedef enum
    /* book-keeping tokens: end of file and invalid input */
   {ENDFILE,ERROR,
    /* reserved words */
    ELSE,IF,INT,RETURN,VOID,WHILE,
    /* multicharacter tokens: numbers and names */
    ID,NUM,
    /* special symbols and operators */
    ASSIGN, EQ, LT, LTE, GT, GTE, NEQ,      /* =  ==  <  <=  >  >=  != */
    PLUS, MINUS, TIMES, OVER,               /* +  -  *  /              */
    LPAREN, RPAREN, LBRACKET, RBRACKET,     /* (  )  [  ]              */
    LBRACE, RBRACE, SEMI, COMMA             /* {  }  ;  ,              */
   } TokenType;

 FILE* source; /* source code text file (not used: flex reads from yyin) */
 FILE* listing; /* listing output text file (result.txt) */
extern FILE* code; /* code text file for TM simulator (not used by the scanner) */

int lineno; /* source line number for listing */

/**************************************************/
/***********   Syntax tree for parsing ************/
/**************************************************/

/* Note: the scanner does not use anything from here down.   */
/* The syntax tree and the flags below are kept from TINY    */
/* for the later parsing phase.                              */

typedef enum {StmtK,ExpK} NodeKind;
typedef enum {IfK,RepeatK,AssignK,ReadK,WriteK} StmtKind;
typedef enum {OpK,ConstK,IdK} ExpKind;

/* ExpType is used for type checking */
typedef enum {Void,Integer,Boolean} ExpType;

#define MAXCHILDREN 3

typedef struct treeNode
   { struct treeNode * child[MAXCHILDREN];
     struct treeNode * sibling;
     int lineno;
     NodeKind nodekind;
     union { StmtKind stmt; ExpKind exp;} kind;
     union { TokenType op;
             int val;
             char * name; } attr;
     ExpType type; /* for type checking of exps */
   } TreeNode;

/**************************************************/
/***********   Flags for tracing       ************/
/**************************************************/

/* EchoSource = TRUE causes the source program to
 * be echoed to the listing file with line numbers
 * during parsing
 */
extern int EchoSource;

/* TraceScan = TRUE causes token information to be
 * printed to the listing file as each token is
 * recognized by the scanner
 */
 int TraceScan;

/* TraceParse = TRUE causes the syntax tree to be
 * printed to the listing file in linearized form
 * (using indents for children)
 */
extern int TraceParse;

/* TraceAnalyze = TRUE causes symbol table inserts
 * and lookups to be reported to the listing file
 */
extern int TraceAnalyze;

/* TraceCode = TRUE causes comments to be written
 * to the TM code file as code is generated
 */
extern int TraceCode;

/* Error = TRUE prevents further passes if an error occurs */
extern int Error;
#endif
