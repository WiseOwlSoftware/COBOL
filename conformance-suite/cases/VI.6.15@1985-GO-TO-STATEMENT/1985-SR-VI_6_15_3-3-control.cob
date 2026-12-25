      *>--- conformance-case
      *> id: 1985-SR-VI_6_15_3-3-control
      *> rules: [1985-SR-VI.6.15.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.15.3 SR3: "A format 1 GO TO statement, without
      *> procedure-name-1, can only appear in a single statement
      *> paragraph." The program without the violation; the control of
      *> 1985-SR-VI_6_15_3-3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBQC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START".
           GO TO P2.
       P1.
<<         GO TO.
       P2.
           DISPLAY "DONE".
           STOP RUN.
