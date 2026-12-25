      *>--- conformance-case
      *> id: 1985-SR-XVI_1_4_1-p1-control
      *> rules: [1985-SR-XVI.1.4.1-p1]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-XVI_1_4_1-p1: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P08BC.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           PERFORM P OF A-SEC.
           PERFORM P OF B-SEC.
           STOP RUN.
       A-SEC SECTION 10.
       P.
           DISPLAY "A-P".
       B-SEC SECTION 60.
       P.
           DISPLAY "B-P".
