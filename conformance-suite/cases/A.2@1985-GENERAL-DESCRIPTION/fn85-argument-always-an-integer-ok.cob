      *>--- conformance-case
      *> id: fn85-argument-always-an-integer-ok
      *> rules: [1989-AR-A.2.2-4, 1989-AR-A.2.14.3-1,
      *>    1985-SR-IV.4.3.8.3.3-1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> The control of fn85-factorial-of-a-quotient and
      *> fn85-factorial-of-an-item-with-a-fraction: WS-I + 1 is always
      *> an integer. The factorial of 5 is 120.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FACTEXK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-I PIC 9 VALUE 4.
       01  WS-F PIC 9V9 VALUE 4.0.
       01  WS-N PIC 9(8).
       01  WS-E PIC Z(7)9.
       PROCEDURE DIVISION.
       P-1.
           COMPUTE WS-N = FUNCTION FACTORIAL (WS-I + 1)
           MOVE WS-N TO WS-E
           DISPLAY "FACTORIAL" WS-E
           STOP RUN.
