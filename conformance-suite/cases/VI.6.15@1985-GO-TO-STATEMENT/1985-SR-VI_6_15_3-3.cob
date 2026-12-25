      *>--- conformance-case
      *> id: 1985-SR-VI_6_15_3-3
      *> rules: [1985-SR-VI.6.15.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_6_15_3-3-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.15.3 SR3: "A format 1 GO TO statement, without
      *> procedure-name-1, can only appear in a single statement
      *> paragraph." The paragraph P1 has a DISPLAY statement before
      *> it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBQF.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START".
           GO TO P2.
       P1.
           DISPLAY "IN P1".
<<         GO TO.
       P2.
           DISPLAY "DONE".
           STOP RUN.
