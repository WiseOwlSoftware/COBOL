      *>--- conformance-case
      *> id: 2014-SR-7_2_2_2-9-two-items
      *> rules: [2014-SR-7.2.2.2-9, 2002-SR-7.1.2.2-9]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: 2014-SR-7_2_2_2-9-two-items-control
      *> files: [S7229T.cpy]
      *> source-format: fixed
      *>---
      *> §2014:7.2.2.2 SR9 (§2002:7.1.2.2 SR9): a subscript of text-1 may
      *> be "a single literal or identifier, or an identifier plus or
      *> minus an integer". Here it is an identifier plus an identifier.
      *> Text-1 is archaic, so the control marks its own COPY statement.
      *> Fails if a plus sign between any two operands is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7229T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5) VALUE "abcde".
       01 G VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 1.
       01 J PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY S7229T REPLACING
<<             T (I + J)
               BY T (3).
           STOP RUN.
