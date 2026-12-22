      *>--- conformance-case
      *> id: pb8105-divide-operand-identifier-85
      *> rules: [1985-SR-VI.6.11.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 1985:VI.6.11.3 SR1: "Each identifier must refer to an
      *> elementary numeric item", receivers after GIVING apart.
      *> The operand stands in the statement's own format, not in an
      *> arithmetic expression, so the message cites this rule
      *> (kb/Work PB8105).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8105G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 100.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE E INTO N
           STOP RUN.
