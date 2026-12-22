      *>--- conformance-case
      *> id: pb8105-add-operand-literal
      *> rules: [SR-14.9.2.3-3, 2002-SR-14.8.2.2-3,
      *>     2014-SR-14.9.2.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 2002:14.8.2.2 SR3, 2014:14.9.2.2 SR3 and 2023:14.9.2.3 SR3:
      *> "Literal-1 and literal-2 shall be numeric literals."
      *> The operand stands in the statement's own format, not in an
      *> arithmetic expression, so the message cites this rule
      *> (kb/Work PB8105).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8105D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 100.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD "5" TO N
           STOP RUN.
