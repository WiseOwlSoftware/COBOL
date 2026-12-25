      *>--- conformance-case
      *> id: perform-inline-index-from-noninteger-literal
      *> rules: [2002-SR-14.8.27.2-5, 2014-SR-14.9.27.2-5,
      *>    SR-14.9.28.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: perform_inline_varying_operands
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.3 SR4 b): "The literal in the associated FROM
      *> phrase shall be a positive integer." (§2014:14.9.27.2 SR5,
      *> §2002:14.8.27.2 SR5.) The rule stands under FORMATS 1 AND 2;
      *> here the PERFORM statement is an inline one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFINL08.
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
<<         PERFORM VARYING IX FROM 1.5 BY 1 UNTIL IX > 3
               CONTINUE
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
