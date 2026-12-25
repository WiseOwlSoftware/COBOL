      *>--- conformance-case
      *> id: 1985-SR-XVI_1_4_1-p1
      *> rules: [1985-SR-XVI.1.4.1-p1]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XVI_1_4_1-p1-control
      *>---
      *> §1985:XVI.1.4.1: "Segmentation in no way affects the need for
      *> qualification of procedure-names to insure uniqueness."
      *> Two sections of different segments each hold a paragraph P. The
      *> PERFORM statement names P without a qualifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P08B.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           PERFORM P OF A-SEC.
<<         PERFORM P.
           STOP RUN.
       A-SEC SECTION 10.
       P.
           DISPLAY "A-P".
       B-SEC SECTION 60.
       P.
           DISPLAY "B-P".
