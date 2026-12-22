      *>--- conformance-case
      *> id: pb8105-add-operand-literal-85
      *> rules: [1985-SR-VI.6.6.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 1985:VI.6.6.3 SR2: "Each literal must be a numeric
      *> literal."
      *> The operand stands in the statement's own format, not in an
      *> arithmetic expression, so the message cites this rule
      *> (kb/Work PB8105).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8105H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 100.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD "5" TO N
           STOP RUN.
