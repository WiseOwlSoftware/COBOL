      *>--- conformance-case
      *> id: pb8105-add-operand-identifier
      *> rules: [SR-14.9.2.3-2, 2002-SR-14.8.2.2-2,
      *>     2014-SR-14.9.2.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 2002:14.8.2.2 SR2, 2014:14.9.2.2 SR2 and 2023:14.9.2.3 SR2:
      *> identifier-1 and identifier-2 each reference a numeric data item.
      *> The operand stands in the statement's own format, not in an
      *> arithmetic expression, so the message cites this rule
      *> (kb/Work PB8105).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8105C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 100.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD E TO N
           STOP RUN.
