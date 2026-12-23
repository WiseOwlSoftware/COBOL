      *>--- conformance-case
      *> id: pb8172-numval-c-numeric-item-85
      *> rules: [1989-AR-A.2.30.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8172 - "Argument-1 must be a nonnumeric literal
      *> or alphanumeric data item" (§1989:A.2.30.3 AR1): a numeric
      *> item is refused, and the message names the one category.
      *> COBOL-85 has no class national (§1985:IV.4.3.3 p1: "three
      *> classes: alphabetic, numeric, and alphanumeric").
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
