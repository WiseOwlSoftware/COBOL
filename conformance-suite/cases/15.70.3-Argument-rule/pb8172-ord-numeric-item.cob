      *>--- conformance-case
      *> id: pb8172-ord-numeric-item
      *> rules: [AR-15.70.3-1, 2002-AR-15.57.2-1, 2014-AR-15.65.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8172 - "Argument-1 shall be one character
      *> position in length and shall be of category alphabetic,
      *> alphanumeric, or national" (§2002:15.57.2 AR1,
      *> §2014:15.65.2 AR1, §2023:15.70.3 AR1): the message names
      *> those three categories.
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
