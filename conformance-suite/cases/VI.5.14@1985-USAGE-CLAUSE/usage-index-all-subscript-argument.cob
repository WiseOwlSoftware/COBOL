      *>--- conformance-case
      *> id: usage-index-all-subscript-argument
      *> rules: [1985-SR-VI.5.14.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: usage_integer_all_subscript_argument
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> TE is a table of index data items, and the argument TE (ALL)
      *> names it: an intrinsic function argument, a place that the list of
      *> the rule does not hold at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5XAL1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 TE USAGE INDEX OCCURS 3 INDEXED BY J.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET J TO 1
           SET TE (1) TO J
           SET TE (3) TO J
           SET TE (2) TO J
<<         COMPUTE N = FUNCTION ORD-MAX (TE (ALL))
           DISPLAY N
           STOP RUN.
