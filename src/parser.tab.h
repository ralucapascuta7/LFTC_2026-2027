/* A Bison parser, made by GNU Bison 2.3.  */

/* Skeleton interface for Bison's Yacc-like parsers in C

   Copyright (C) 1984, 1989, 1990, 2000, 2001, 2002, 2003, 2004, 2005, 2006
   Free Software Foundation, Inc.

   This program is free software; you can redistribute it and/or modify
   it under the terms of the GNU General Public License as published by
   the Free Software Foundation; either version 2, or (at your option)
   any later version.

   This program is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
   GNU General Public License for more details.

   You should have received a copy of the GNU General Public License
   along with this program; if not, write to the Free Software
   Foundation, Inc., 51 Franklin Street, Fifth Floor,
   Boston, MA 02110-1301, USA.  */

/* As a special exception, you may create a larger work that contains
   part or all of the Bison parser skeleton and distribute that work
   under terms of your choice, so long as that work isn't itself a
   parser generator using the skeleton or a modified version thereof
   as a parser skeleton.  Alternatively, if you modify or redistribute
   the parser skeleton itself, you may (at your option) remove this
   special exception, which will cause the skeleton and the resulting
   Bison output files to be licensed under the GNU General Public
   License without this special exception.

   This special exception was added by the Free Software Foundation in
   version 2.2 of Bison.  */

/* Tokens.  */
#ifndef YYTOKENTYPE
# define YYTOKENTYPE
   /* Put the tokens into the symbol table, so that GDB and other debuggers
      know about them.  */
   enum yytokentype {
     WHEN = 258,
     AS = 259,
     EMIT = 260,
     IF = 261,
     ELSE = 262,
     FOR = 263,
     IN = 264,
     READ = 265,
     SHOW = 266,
     LAMP = 267,
     BRIGHTNESS = 268,
     COLOR = 269,
     AND = 270,
     OR = 271,
     END = 272,
     EQ = 273,
     NEQ = 274,
     LE = 275,
     GE = 276,
     PLUS = 277,
     MINUS = 278,
     MUL = 279,
     DIV = 280,
     ASSIGN = 281,
     LT = 282,
     GT = 283,
     COLON = 284,
     COMMA = 285,
     LBRACKET = 286,
     RBRACKET = 287,
     LPAREN = 288,
     RPAREN = 289,
     ID = 290,
     CONST = 291,
     LEX_ERROR = 292
   };
#endif
/* Tokens.  */
#define WHEN 258
#define AS 259
#define EMIT 260
#define IF 261
#define ELSE 262
#define FOR 263
#define IN 264
#define READ 265
#define SHOW 266
#define LAMP 267
#define BRIGHTNESS 268
#define COLOR 269
#define AND 270
#define OR 271
#define END 272
#define EQ 273
#define NEQ 274
#define LE 275
#define GE 276
#define PLUS 277
#define MINUS 278
#define MUL 279
#define DIV 280
#define ASSIGN 281
#define LT 282
#define GT 283
#define COLON 284
#define COMMA 285
#define LBRACKET 286
#define RBRACKET 287
#define LPAREN 288
#define RPAREN 289
#define ID 290
#define CONST 291
#define LEX_ERROR 292




#if ! defined YYSTYPE && ! defined YYSTYPE_IS_DECLARED
typedef int YYSTYPE;
# define yystype YYSTYPE /* obsolescent; will be withdrawn */
# define YYSTYPE_IS_DECLARED 1
# define YYSTYPE_IS_TRIVIAL 1
#endif

extern YYSTYPE yylval;

