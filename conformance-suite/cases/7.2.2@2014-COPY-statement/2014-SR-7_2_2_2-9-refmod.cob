      *>--- conformance-case
      *> id: 2014-SR-7_2_2_2-9-refmod
      *> rules: [2014-SR-7.2.2.2-9, 2002-SR-7.1.2.2-9]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: 2014-SR-7_2_2_2-9-refmod-control
      *> files: [S7229R.cpy]
      *> source-format: fixed
      *>---
      *> §2014:7.2.2.2 SR9. A refusal: the identifier specified in
      *> the reference modifier of text-1 is a function-identifier
      *> of a user-defined function (a subscript and an argument
      *> have their own cases): "Function identifiers in text-1 or
      *> text-2 shall be intrinsic function references only". Text-1 is
      *> archaic, so the control marks its own COPY statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7229R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5) VALUE "abcde".
       01 G VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 1.
       01 J PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY S7229R REPLACING S (FUNCTION MYUF (1): 1)
               BY S (1: 1).
           STOP RUN.
