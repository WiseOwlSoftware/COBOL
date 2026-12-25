      *>--- conformance-case
      *> id: pb7781-copy-replacing-later-function-refused
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: pb7781-copy-replacing-later-function-refused-control
      *> files: [CPYIDFMT.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR9 - "Function identifiers in text-1 or text-2
      *> shall be intrinsic function references only": neither edition
      *> has an intrinsic function CONCAT. Text-1 is archaic, so the
      *> control marks its own COPY statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7781D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY CPYIDFMT REPLACING FUNCTION CONCAT (G G)
               BY G.
           STOP RUN.
