      *>--- conformance-case
      *> id: pb8172-ord-numeric-item-85
      *> rules: [1989-AR-A.2.31.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8172 - "Argument-1 must be one character in
      *> length and must be class alphabetic or alphanumeric"
      *> (§1989:A.2.31.3 AR1): the message names those two classes
      *> and no class national, which COBOL-85 does not have.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8172.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N      PIC 9.
       01  R      PIC S9(9)V99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION ORD (N).
           STOP RUN.
