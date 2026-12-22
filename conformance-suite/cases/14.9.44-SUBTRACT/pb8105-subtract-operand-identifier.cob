      *>--- conformance-case
      *> id: pb8105-subtract-operand-identifier
      *> rules: [SR-14.9.44.3-2, 2002-SR-14.8.40.2-2,
      *>     2014-SR-14.9.40.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 2002:14.8.40.2 SR2, 2014:14.9.40.2 SR2 and 2023:14.9.44.3 SR2:
      *> "Identifier-1 and identifier-2 shall reference numeric data
      *> items."
      *> The operand stands in the statement's own format, not in an
      *> arithmetic expression, so the message cites this rule
      *> (kb/Work PB8105).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8105E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 100.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SUBTRACT E FROM N
           STOP RUN.
