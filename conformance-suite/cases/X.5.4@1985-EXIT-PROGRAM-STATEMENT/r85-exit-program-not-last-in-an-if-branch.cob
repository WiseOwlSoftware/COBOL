      *>--- conformance-case
      *> id: r85-exit-program-not-last-in-an-if-branch
      *> rules: [1985-SR-X.5.4.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-exit-program-not-last-in-an-if-branch-control
      *> source-format: fixed
      *>---
      *> §1985:X.5.4.3 SR1: "If an EXIT PROGRAM statement appears in a
      *> consecutive sequence of imperative statements within a
      *> sentence, it must appear as the last statement in that
      *> sequence." The sequence is a branch of an IF statement. The
      *> control writes EXIT PROGRAM last in that branch.
      *> Fails if only the statements at the top level of the sentence
      *> are checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10EXI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           IF F = "Y"
<<             EXIT PROGRAM
               DISPLAY "BRANCH"
           END-IF.
           DISPLAY "END".
           STOP RUN.
