/****************************************************/
/* File: util.h                                     */
/* Utility functions for the C-Minus compiler       */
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
#ifndef _UTIL_H_
#define _UTIL_H_

/* Procedure printToken prints a token
 * and its lexeme to the listing file
 * (the only function here the scanner uses)
 */
void printToken( TokenType, const char* );

/* The functions below are kept from TINY for the */
/* later parsing phase. The scanner does not use them. */

/* Function newStmtNode creates a new statement
 * node for syntax tree construction
 */
TreeNode * newStmtNode(StmtKind);

/* Function newExpNode creates a new expression
 * node for syntax tree construction
 */
TreeNode * newExpNode(ExpKind);

/* Function copyString allocates and makes a new
 * copy of an existing string
 */
char * copyString( char * );

/* procedure printTree prints a syntax tree to the
 * listing file using indentation to indicate subtrees
 */
void printTree( TreeNode * );

#endif
