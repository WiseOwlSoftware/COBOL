      *>--- conformance-case
      *> id: 2002-AR-15_2-5
      *> rules: [2002-AR-15.2-5, 2002-AR-15.2-9, AR-15.3-6,
      *>    2014-AR-15.3-5, AR-15.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.2 5): "An arithmetic expression that will always
      *> result in an integer value or an integer data item shall be
      *> specified. The value of the arithmetic expression, including
      *> operational sign, is used in determining the value of the
      *> function." FACTORIAL of 2 + 3 is 120; MOD of 9 - 20 by 5 is
      *> 4, where a lost sign gives 1. 9): "An arithmetic expression
      *> or a numeric data item shall be specified. The value of the
      *> arithmetic expression is used": ABS of 1.5 - 4 is 2.5 and
      *> INTEGER of the item -1.5 is -2.
      *> Under native arithmetic a function's value is an
      *> approximation (§2002:15.3.1), so each is stored ROUNDED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC S9(3) VALUE 9.
       01 N PIC S9V9 VALUE -1.5.
       01 R PIC S9(5)V9.
       01 R-E PIC -(5)9.9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R ROUNDED = FUNCTION FACTORIAL (2 + 3)
           MOVE R TO R-E
           DISPLAY "FACTORIAL " R-E
           COMPUTE R ROUNDED = FUNCTION MOD (I, 5)
           MOVE R TO R-E
           DISPLAY "MOD ITEM  " R-E
           COMPUTE R ROUNDED = FUNCTION MOD (I - 20, 5)
           MOVE R TO R-E
           DISPLAY "MOD MINUS " R-E
           COMPUTE R ROUNDED = FUNCTION ABS (1.5 - 4)
           MOVE R TO R-E
           DISPLAY "ABS       " R-E
           COMPUTE R ROUNDED = FUNCTION INTEGER (N)
           MOVE R TO R-E
           DISPLAY "INTEGER   " R-E
           STOP RUN.
