      *>--- conformance-case
      *> id: perform-inline-from-index-by-noninteger-item
      *> rules: [2002-SR-14.8.27.2-6, 2014-SR-14.9.27.2-6,
      *>    SR-14.9.28.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: perform_inline_varying_operands
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.3 SR5 b): "The identifier in the associated BY
      *> phrase shall reference an integer data item." (§2014:14.9.27.2
      *> SR6, §2002:14.8.27.2 SR6.) The rule stands under FORMATS 1 AND
      *> 2; here the PERFORM statement is an inline one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFINL14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  E PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  I PIC 9 VALUE 1.
       01  J PIC 9 VALUE 1.
       01  K PIC 9 VALUE 1.
       01  F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1
<<         PERFORM VARYING I FROM IX BY F UNTIL I > 3
               CONTINUE
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
