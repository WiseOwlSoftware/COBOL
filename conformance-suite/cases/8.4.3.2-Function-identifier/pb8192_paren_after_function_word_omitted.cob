      *>--- conformance-case
      *> id: pb8192_paren_after_function_word_omitted
      *> rules: [2002-SR-8.4.2.2.2-4, 2014-SR-8.4.2.2.2-6, SR-8.4.3.2.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8192.
      *> The same without the word FUNCTION, and with user-defined
      *> functions: TWO has no parameters, TWICE has one.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TWO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 99.
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           MOVE 2 TO R
           GOBACK.
       END FUNCTION TWO.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 99.
       01 R PIC 99.
       PROCEDURE DIVISION USING X RETURNING R.
       MAIN-P.
           COMPUTE R = X * 2
           GOBACK.
       END FUNCTION TWICE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TWO
           FUNCTION TWICE
           FUNCTION PI INTRINSIC
           FUNCTION MAX INTRINSIC
           FUNCTION CURRENT-DATE INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 9.
       01 B PIC 99 VALUE 5.
       01 N PIC 99.
       01 TAB.
          02 ROW-1 OCCURS 3 TIMES.
             03 CEL PIC 99 OCCURS 4 TIMES.
       01 S PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE MAX (PI (A) B) TO N
           DISPLAY "MAX " N
      *> 9 * 3 is of the second argument.
           MOVE MAX (PI (A) * 3 B) TO N
           DISPLAY "TERM " N
           COMPUTE N = FUNCTION SUM (FUNCTION TWO (A) B)
           DISPLAY "USER " N
           COMPUTE N = FUNCTION SUM (TWO (A) * 2 B)
           DISPLAY "OMITTED " N
      *> Two subscripts, 2 and 3.
           MOVE 0 TO ROW-1 (1)
           MOVE 23 TO CEL (2 3)
           DISPLAY "SUBSCRIPTS " CEL (TWO (B - 2))
           DISPLAY "SUBSCRIPTS " CEL (FUNCTION TWO (B - 2))
      *> TWICE has a parameter: the parenthesis is its own.
           COMPUTE N = FUNCTION SUM (TWICE (A) B)
           DISPLAY "PARAMETER " N
           MOVE CURRENT-DATE (1:8) TO S
           IF S IS NUMERIC DISPLAY "MODIFIED" END-IF
           STOP RUN.
