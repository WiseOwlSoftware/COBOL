      *>--- conformance-case
      *> id: pb7781-copy-replacing-user-function-text-2-refused-control
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> accept: [2002, 2014]
      *> files: [CPYIDFMT.cpy]
      *> source-format: fixed
      *>---
      *> The control of pb7781-copy-replacing-user-function-text-2-refused:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7781BK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY CPYIDFMT REPLACING FUNCTION LENGTH (G)
<<             BY FUNCTION LENGTH (T (1)).
           STOP RUN.
