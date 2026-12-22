      *>--- conformance-case
      *> id: pb8105-divide-operand-identifier
      *> rules: [SR-14.9.12.3-1, 2002-SR-14.8.11.2-1,
      *>     2014-SR-14.9.11.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 2002:14.8.11.2 SR1, 2014:14.9.11.2 SR1 and 2023:14.9.12.3 SR1:
      *> "Identifier-1 and identifier-2 shall reference an elementary
      *> data item of category numeric."
      *> The operand stands in the statement's own format, not in an
      *> arithmetic expression, so the message cites this rule
      *> (kb/Work PB8105).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8105A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 100.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE E INTO N
           STOP RUN.
