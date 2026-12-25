      *>--- conformance-case
      *> id: alter-from-another-independent-segment-control
      *> rules: [1985-SR-XVI.3.3.1-p1, 1985-GR-VI.6.7.4-2]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of alter-from-another-independent-segment.
      *> §1985:XVI.3.3.1: "A GO TO statement in a section whose
      *> segment-number is greater than or equal to 50 must not be
      *> referred to by an ALTER statement in a section with a different
      *> segment-number." Both sections have the
      *> segment-number 60, so the ALTER statement is allowed and
      *> control goes to IB-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTSEG60.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO IA-1.
       IA-SEC SECTION 60.
       IA-1.
<<         ALTER IB-JUMP TO PROCEED TO IB-2.
           GO TO IB-JUMP.
       IB-SEC SECTION 60.
       IB-JUMP.
           GO TO IB-3.
       IB-2.
           DISPLAY "ALTERED".
           STOP RUN.
       IB-3.
           DISPLAY "NORMAL".
           STOP RUN.
