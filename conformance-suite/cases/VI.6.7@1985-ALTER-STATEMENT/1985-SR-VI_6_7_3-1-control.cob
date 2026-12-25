      *>--- conformance-case
      *> id: 1985-SR-VI_6_7_3-1-control
      *> rules: [1985-SR-VI.6.7.3-1, 1985-SR-VI.6.15.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-VI_6_7_3-1: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTR85C.
       PROCEDURE DIVISION.
       P0.
<<         ALTER P1 TO PROCEED TO P3.
       P1.
<<         GO TO P2.
       P2.
           DISPLAY "P2".
           STOP RUN.
       P3.
           DISPLAY "P3".
           STOP RUN.
