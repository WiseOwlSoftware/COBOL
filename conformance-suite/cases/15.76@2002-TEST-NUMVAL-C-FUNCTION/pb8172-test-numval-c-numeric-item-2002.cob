      *>--- conformance-case
      *> id: pb8172-test-numval-c-numeric-item-2002
      *> rules: [2002-AR-15.76.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8172 - "Argument-1 shall be of class
      *> alphanumeric or national" (§2002:15.76.2 AR1): this
      *> edition says class, so the message does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8172.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N      PIC 9(3).
       01  R      PIC S9(9)V99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION TEST-NUMVAL-C (N).
           STOP RUN.
