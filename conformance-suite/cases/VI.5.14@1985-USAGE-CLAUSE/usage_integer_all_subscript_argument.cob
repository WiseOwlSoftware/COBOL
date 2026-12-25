      *>--- conformance-case
      *> id: usage_integer_all_subscript_argument
      *> rules: [1985-SR-VI.5.14.3-5]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> The control of usage-index-all-subscript-argument: the same program
      *> with the violation removed (the table holds integers). The second
      *> element is the largest.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5XAL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 TE PIC 9 OCCURS 3.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO TE (1)
           MOVE 3 TO TE (2)
           MOVE 2 TO TE (3)
           COMPUTE N = FUNCTION ORD-MAX (TE (ALL))
           IF N = 2
               DISPLAY "SECOND"
           END-IF
           STOP RUN.
