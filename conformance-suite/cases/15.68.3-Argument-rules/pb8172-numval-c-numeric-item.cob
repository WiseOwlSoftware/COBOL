      *>--- conformance-case
      *> id: pb8172-numval-c-numeric-item
      *> rules: [AR-15.68.3-1, 2002-AR-15.55.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8172 - "Argument-1 shall be of category
      *> alphanumeric or national" (§2002:15.55.2 AR1,
      *> §2014:15.63.2 AR1, §2023:15.68.3 AR1): a numeric item is
      *> refused, and the message names the two categories of the
      *> rule. A numeric-edited item is of neither category, so the
      *> refusal does not offer one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8172.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N      PIC 9(3).
       01  R      PIC S9(9)V99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION NUMVAL-C (N).
           STOP RUN.
