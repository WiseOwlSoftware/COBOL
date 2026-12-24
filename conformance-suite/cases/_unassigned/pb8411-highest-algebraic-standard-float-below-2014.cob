      *>--- conformance-case
      *> id: pb8411-highest-algebraic-standard-float-below-2014
      *> rules: []
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8411. §2014:15.39.2 AR2: "If standard arithmetic is in
      *> effect, argument-1 shall not be a data item whose data
      *> description entry specifies FLOAT-BINARY-32, ..." COBOL-2002 has
      *> neither the rule nor the usage: F is refused there for its usage
      *> (COBOL0900), not as an argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8411-BELOW.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-BINARY-32.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION HIGHEST-ALGEBRAIC (F) NOT = 0
               DISPLAY "ACCEPTED" END-IF
           STOP RUN.
