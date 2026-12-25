      *>--- conformance-case
      *> id: 2014-SR-7_2_2_2-9-two-items-control
      *> rules: [2014-SR-7.2.2.2-9, 2002-SR-7.1.2.2-9]
      *> accept: [2002, 2014]
      *> files: [S7229T.cpy]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-7_2_2_2-9-two-items: the subscript is an
      *> identifier plus an integer. Text-1 matches nothing in the
      *> library text, which is copied unchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7229TK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5) VALUE "abcde".
       01 G VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 1.
       01 J PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY S7229T REPLACING
<<             T (I + 1)
               BY T (3).
           STOP RUN.
