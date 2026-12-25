      *>--- conformance-case
      *> id: pb5700-copy-replacing-subscript-arithmetic-refused-control
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> accept: [2002, 2014]
      *> files: [PB5700S.cpy]
      *> source-format: fixed
      *>---
      *> The control of pb5700-copy-replacing-subscript-arithmetic-refused:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5700GK.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 1.
       01 J PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY PB5700S REPLACING T(I) BY T(3).
           STOP RUN.
