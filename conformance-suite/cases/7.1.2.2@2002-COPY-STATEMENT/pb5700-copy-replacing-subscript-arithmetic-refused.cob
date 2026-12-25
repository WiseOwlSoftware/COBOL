      *>--- conformance-case
      *> id: pb5700-copy-replacing-subscript-arithmetic-refused
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: pb5700-copy-replacing-subscript-arithmetic-refused-control
      *> files: [PB5700S.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR9 - "it shall not include any arithmetic
      *> expressions as subscripts with the exception of a single
      *> literal or identifier, or an identifier plus or minus an
      *> integer": the subscript of text-1 is the expression I * 2.
      *> Text-1 is archaic, so the control marks its own COPY statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5700G.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 1.
       01 J PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY PB5700S REPLACING T(I * 2) BY T(3).
           STOP RUN.
