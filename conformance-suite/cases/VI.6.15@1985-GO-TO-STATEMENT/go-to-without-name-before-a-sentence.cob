      *>--- conformance-case
      *> id: go-to-without-name-before-a-sentence
      *> rules: [1985-SR-VI.6.15.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_6_15_3-3-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.15.3 SR3: "A format 1 GO TO statement, without
      *> procedure-name-1, can only appear in a single statement
      *> paragraph."
      *> The GO TO statement is the first sentence of the paragraph P1
      *> and a DISPLAY sentence follows. Fails if the marked line is
      *> accepted in silence, as by a compiler that looks only at what
      *> stands before the statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTONN1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START".
           GO TO P2.
       P1.
<<         GO TO.
           DISPLAY "IN P1".
       P2.
           DISPLAY "DONE".
           STOP RUN.
