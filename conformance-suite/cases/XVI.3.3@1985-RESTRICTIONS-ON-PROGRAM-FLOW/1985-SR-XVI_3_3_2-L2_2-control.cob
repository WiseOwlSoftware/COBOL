      *>--- conformance-case
      *> id: 1985-SR-XVI_3_3_2-L2_2-control
      *> rules: [1985-SR-XVI.3.3.2-p2, 1985-SR-XVI.3.3.2-L2.2]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-XVI_3_3_2-L2_2: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGPF4C.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO P-1.
       A-SEC SECTION 10.
       A-1.
           DISPLAY "A".
       B-SEC SECTION 60.
       B-1.
           DISPLAY "B".
       PRF-SEC SECTION 60.
       P-1.
           PERFORM B-SEC.
           DISPLAY "DONE".
           STOP RUN.
