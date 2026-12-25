      *>--- conformance-case
      *> id: 1985-SR-XVI_3_3_2-1-control
      *> rules: [1985-SR-XVI.3.3.2-p1, 1985-SR-XVI.3.3.2-1,
      *>    1985-GR-VI.6.21.4-15]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-XVI_3_3_2-1: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGPF1C.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO P-1.
       A-SEC SECTION 20.
       A-1.
           DISPLAY "A".
       B-SEC SECTION 30.
       B-1.
           DISPLAY "B".
       PRF-SEC SECTION 10.
       P-1.
           PERFORM A-SEC THRU B-SEC.
           DISPLAY "DONE".
           STOP RUN.
