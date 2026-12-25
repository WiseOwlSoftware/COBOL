      *>--- conformance-case
      *> id: pb7781-copy-replacing-invocation-in-argument-refused
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: pb7781-copy-replacing-invocation-in-argument-refused-control
      *> files: [CPYIDFMT.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR9 - "The format of any identifier specified in
      *> subscripts, reference modifiers, or function arguments shall
      *> be": the argument is an inline method invocation. Text-1 is
      *> archaic, so the control marks its own COPY statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7781J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY CPYIDFMT REPLACING FUNCTION LENGTH (O :: "M")
               BY I.
           STOP RUN.
