      *>--- conformance-case
      *> id: pb4711-concat-boolean-expression-control
      *> rules: [AR-15.18.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of pb4711-concat-boolean-expression: the two data
      *> items are arguments of their own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCONCATBOOLEXPRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 USAGE DISPLAY VALUE B"1".
       01 B0 PIC 1 USAGE DISPLAY VALUE B"0".
       01 T PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION CONCAT("ab" B1 B0) TO T
           DISPLAY T
           STOP RUN.
