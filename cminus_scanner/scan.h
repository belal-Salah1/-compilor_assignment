/****************************************************/
/* File: scan.h                                     */
/* The scanner interface for the C-Minus compiler   */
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
#ifndef _SCAN_H_
#define _SCAN_H_

/* MAXTOKENLEN is the maximum size of a token */
/* (longer tokens are still one token, but their printed text is cut) */
#define MAXTOKENLEN 40

/* tokenString array stores the lexeme of each token */
/* (+1 for the '\0' that ends a C string) */
extern char tokenString[MAXTOKENLEN+1];

/* function getToken returns the
 * next token in source file
 * (its code is at the end of TINY.flex)
 */
TokenType getToken(void);

#endif
