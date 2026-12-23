      *>--- conformance-case
      *> id: 2014-SR-7_2_2_2-9-two-items
      *> rules: [2014-SR-7.2.2.2-9]
      *> files: [S7229T.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.2.2 SR9. A refusal: the subscript of text-1 is
      *> an identifier plus an identifier; only "an identifier plus
      *> or minus an integer" is excepted. Conforming control:
      *> pb5700-copy-replacing-subscript-offset-accepted (I + 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7229T.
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
               T (I + J)
               BY T (3).
           STOP RUN.
