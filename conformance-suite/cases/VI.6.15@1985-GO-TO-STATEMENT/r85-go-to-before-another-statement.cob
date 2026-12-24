      *>--- conformance-case
      *> id: r85-go-to-before-another-statement
      *> rules: [1985-SR-VI.6.15.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.15.3 SR4: "If a GO TO statement represented by
      *> format 1 appears in a consecutive sequence of imperative
      *> statements within a sentence, it must appear as the last
      *> statement in that sequence."
      *> A DISPLAY statement follows the GO TO statement in the same
      *> sentence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C38.
       PROCEDURE DIVISION.
       M.
           DISPLAY "S" GO TO P1 DISPLAY "T".
           STOP RUN.
       P1.
           DISPLAY "P1".
