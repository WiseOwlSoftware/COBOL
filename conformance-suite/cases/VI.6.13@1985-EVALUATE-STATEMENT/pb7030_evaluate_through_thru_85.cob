      *>--- conformance-case
      *> id: pb7030_evaluate_through_thru_85
      *> rules: [1985-SR-VI.6.13.3-3, 1985-FMT-VI.6.13.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.13.3 SR3 - THROUGH and THRU are equivalent, so a
      *> range written with either selects the same values; the second
      *> subject here is a literal (§1985:VI.6.13.2, literal-2) and the
      *> upper bound of a range in the second object may be an
      *> identifier (identifier-6). §1985:VI.6.13.4 GR1, GR2 - a range
      *> includes every value from the first operand to the second; a
      *> WHEN is selected when every selection object is satisfied;
      *> ANY is always satisfied; §1985:VI.6.13.4 GR3b - WHEN OTHER runs
      *> when no WHEN is.
      *> HI is 9 and LO is 6. L1: X 2 and the subject 7 match WHEN 1
      *> THROUGH 3 ALSO 5 THRU HI. L2: X 5 skips the first WHEN (5 is
      *> not in 1 THROUGH 3) and matches WHEN 4 THRU 6 ALSO LO THROUGH
      *> HI (7 is in 6 to 9). L3: X 8 matches no WHEN, so WHEN OTHER
      *> runs. L4: X 6 and the subject 3 fail 4 THRU 6 ALSO LO THRU HI
      *> (3 is below 6), so the later WHEN 6 ALSO ANY is selected.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030O1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9 VALUE 2.
       01  Y PIC 9 VALUE 3.
       01  HI PIC 9 VALUE 9.
       01  LO PIC 9 VALUE 6.
       PROCEDURE DIVISION.
       P1.
           EVALUATE X ALSO 7
               WHEN 1 THROUGH 3 ALSO 5 THRU HI
                   DISPLAY "L1 FIRST"
               WHEN OTHER
                   DISPLAY "L1 OTHER"
           END-EVALUATE.
           MOVE 5 TO X.
           EVALUATE X ALSO 7
               WHEN 1 THROUGH 3 ALSO ANY
                   DISPLAY "L2 FIRST"
               WHEN 4 THRU 6 ALSO LO THROUGH HI
                   DISPLAY "L2 SECOND"
               WHEN OTHER
                   DISPLAY "L2 OTHER"
           END-EVALUATE.
           MOVE 8 TO X.
           EVALUATE X ALSO 7
               WHEN 1 THROUGH 3 ALSO ANY
                   DISPLAY "L3 FIRST"
               WHEN 4 THRU 6 ALSO LO THROUGH HI
                   DISPLAY "L3 SECOND"
               WHEN OTHER
                   DISPLAY "L3 OTHER"
           END-EVALUATE.
           MOVE 6 TO X.
           EVALUATE X ALSO Y
               WHEN 4 THRU 6 ALSO LO THROUGH HI
                   DISPLAY "L4 FIRST"
               WHEN 6 ALSO ANY
                   DISPLAY "L4 SECOND"
           END-EVALUATE.
           STOP RUN.
