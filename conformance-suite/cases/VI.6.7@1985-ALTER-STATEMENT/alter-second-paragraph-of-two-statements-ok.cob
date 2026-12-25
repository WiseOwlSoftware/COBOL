      *>--- conformance-case
      *> id: alter-second-paragraph-of-two-statements-ok
      *> rules: [1985-SR-VI.6.7.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of alter-second-paragraph-of-two-statements: the
      *> same program with the violation removed. P1 goes to P2 and P2
      *> to P4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTSEC2-C.
       PROCEDURE DIVISION.
       P0.
<<         ALTER P1 TO PROCEED TO P2 P2 TO PROCEED TO P4.
       P1.
           GO TO P3.
       P2.
<<         GO TO P3.
       P3.
           DISPLAY "P3".
           STOP RUN.
       P4.
           DISPLAY "P4".
           STOP RUN.
