      *>--- conformance-case
      *> id: pb8105-divide-operand-literal
      *> rules: [SR-14.9.12.3-3, 2002-SR-14.8.11.2-3,
      *>     2014-SR-14.9.11.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 2002:14.8.11.2 SR3, 2014:14.9.11.2 SR3 and 2023:14.9.12.3 SR3:
      *> "Literal-1 and literal-2 shall be numeric literals."
      *> The operand stands in the statement's own format, not in an
      *> arithmetic expression, so the message cites this rule
      *> (kb/Work PB8105).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8105B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 100.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE "5" INTO N
           STOP RUN.
