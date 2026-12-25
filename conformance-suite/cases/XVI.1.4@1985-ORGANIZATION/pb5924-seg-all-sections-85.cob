      *>--- conformance-case
      *> id: pb5924-seg-all-sections-85
      *> rules: [1985-SR-XVI.1.4.1-p1]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-seg-all-sections-85-control
      *>---
      *> §1985:XVI.1.4.1: "However, when segmentation is used, the
      *> entire Procedure Division must be in sections."
      *> S1 has a segment-number, so segmentation is used, and the
      *> paragraph P0 before it is in no section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGNS.
       PROCEDURE DIVISION.
<<     P0.
           DISPLAY "P0".
       S1 SECTION 50.
       P1.
           DISPLAY "P1".
           STOP RUN.
