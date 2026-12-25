      *>--- conformance-case
      *> id: pb7781-copy-replacing-subscript-in-parentheses-refused
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: pb7781-copy-replacing-subscript-in-parentheses-refused-control
      *> files: [CPYIDFMT.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR9 - "it shall not include any arithmetic
      *> expressions as subscripts with the exception of a single
      *> literal or identifier, or an identifier plus or minus an
      *> integer": the subscript is the expression I * 2 in parentheses.
      *> Text-1 is archaic, so the control marks its own COPY statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7781L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY CPYIDFMT REPLACING T ((I * 2))
               BY T (3).
           STOP RUN.
