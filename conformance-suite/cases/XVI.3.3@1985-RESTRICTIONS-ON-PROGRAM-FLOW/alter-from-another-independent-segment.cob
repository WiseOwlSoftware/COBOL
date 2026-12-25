      *>--- conformance-case
      *> id: alter-from-another-independent-segment
      *> rules: [1985-SR-XVI.3.3.1-p1, 1985-GR-VI.6.7.4-2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "segment-numbers and the reference stand in the text"}
      *> control: alter-from-another-independent-segment-control
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.3.3.1: "A GO TO statement in a section whose
      *> segment-number is greater than or equal to 50 must not be
      *> referred to by an ALTER statement in a section with a different
      *> segment-number." The GO TO statement of IB-JUMP is in
      *> segment 61 and the ALTER statement in segment 60, an
      *> independent segment too. A compiler that asks only whether the
      *> ALTER statement is in an independent segment accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTSEG61.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO IA-1.
       IA-SEC SECTION 60.
       IA-1.
<<         ALTER IB-JUMP TO PROCEED TO IB-2.
           GO TO IB-JUMP.
       IB-SEC SECTION 61.
       IB-JUMP.
           GO TO IB-3.
       IB-2.
           DISPLAY "ALTERED".
           STOP RUN.
       IB-3.
           DISPLAY "NORMAL".
           STOP RUN.
