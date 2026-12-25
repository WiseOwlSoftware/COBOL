      *>--- conformance-case
      *> id: fn85-factorial-of-an-item-with-a-fraction
      *> rules: [1989-AR-A.2.2-4, 1989-AR-A.2.14.3-1,
      *>    1985-SR-IV.4.3.8.3.3-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the argument rule states that the argument is an
      *>    integer, and the PICTURE of the item has a fraction"}
      *> control: fn85-argument-always-an-integer-ok
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.2 AR4: "An arithmetic expression which will always
      *> result in an integer value must be specified." WS-F is 4.0
      *> here, but its PICTURE gives it a fraction. A compiler that
      *> looks only at literals accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FACTEX2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-I PIC 9 VALUE 4.
       01  WS-F PIC 9V9 VALUE 4.0.
       01  WS-N PIC 9(8).
       01  WS-E PIC Z(7)9.
       PROCEDURE DIVISION.
       P-1.
<<         COMPUTE WS-N = FUNCTION FACTORIAL (WS-F)
           MOVE WS-N TO WS-E
           DISPLAY "FACTORIAL" WS-E
           STOP RUN.
