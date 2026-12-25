      *>--- conformance-case
      *> id: r85-perform-range-excluded-or-overlapping
      *> rules: [1985-GR-VI.6.21.4-14, 1985-GR-IV.4.4.2-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.4 GR14: "the sequence of procedures associated
      *> with the included PERFORM must itself either be totally
      *> included in, or totally excluded from, the logical sequence
      *> referred to by the first PERFORM." The second and the third
      *> illustration are written here.
      *> PERFORM X1, whose range performs F THRU J, a sequence outside
      *> X1. PERFORM A THRU M and PERFORM F THRU J overlap in the
      *> source, and neither is active when the other is executed: M
      *> ends the first and not the second, J ends the second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PFOV.
       PROCEDURE DIVISION.
       P1.
           PERFORM A THRU M.
           DISPLAY "BACK 1".
           PERFORM F THRU J.
           DISPLAY "BACK 2".
           PERFORM X1.
           DISPLAY "BACK 3".
           PERFORM A THRU M.
           DISPLAY "BACK 4".
           STOP RUN.
       A.
           DISPLAY "A".
       F.
           DISPLAY "F".
       M.
           DISPLAY "M".
       J.
           DISPLAY "J".
       X1.
           DISPLAY "X1".
           PERFORM F THRU J.
           DISPLAY "X1 END".
