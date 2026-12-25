      *>--- conformance-case
      *> id: boolean_compute_of_b_not_zero
      *> rules: [GR-14.9.8.4-3, 2014-GR-14.9.7.3-3, 2002-GR-14.8.7.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.8.4 GR3 (§2014:14.9.7.3 GR3, §2002:14.8.7.3 GR3):
      *> the value has the boolean positions of "the largest boolean
      *> item referenced in the expression", and the receiving item is
      *> not in the expression. ZERO as the operand of B-NOT is one
      *> position (§2023:8.3.3.6.4 GR3 b; §2014:8.3.1.2.5.3 GR2 c and
      *> §2002:8.3.1.2.5.3 GR2 c), so the value is 1. It is aligned at
      *> the left and filled with boolean zeros (§2023:14.6.8.6; by the
      *> MOVE rules at 2002, §2002:14.8.24.3 GR4 d): 100000. Both
      *> receiving items, a bit group and an elementary item, hold
      *> something else before.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26BNZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H GROUP-USAGE BIT.
          05 HA PIC 1(6) VALUE B"010101".
       01 B6 PIC 1(6) USAGE BIT VALUE B"010101".
       01 E PIC X(6).
       PROCEDURE DIVISION.
       M-P.
           COMPUTE H = B-NOT ZERO
           MOVE H TO E
           DISPLAY "GROUP " E
           COMPUTE B6 = B-NOT ZERO
           MOVE B6 TO E
           DISPLAY "ITEM  " E
           GOBACK.
