      *>--- conformance-case
      *> id: go-to-without-name-in-a-shared-sentence
      *> rules: [1985-SR-VI.6.15.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_6_15_3-3-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.15.3 SR3: "A format 1 GO TO statement, without
      *> procedure-name-1, can only appear in a single statement
      *> paragraph."
      *> The paragraph P1 has one sentence of two statements, and the
      *> GO TO statement is the last of them, as SR4 asks. Fails if the
      *> sentences of the paragraph are counted and not its statements.
      *> The marked line holds an obsolete element, as in the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTONN2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START".
           GO TO P2.
       P1.
<<         DISPLAY "IN P1" GO TO.
       P2.
           DISPLAY "DONE".
           STOP RUN.
