      *>--- conformance-case
      *> id: 1985-SR-X_5_4_3-1
      *> rules: [1985-SR-X.5.4.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-X_5_4_3-1-ok
      *> source-format: fixed
      *>---
      *> §1985:X.5.4.3 SR1: an EXIT PROGRAM statement in a consecutive
      *> sequence of imperative statements within a sentence shall be
      *> the last statement of that sequence. DISPLAY follows it. The
      *> control writes EXIT PROGRAM last. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITP.
       PROCEDURE DIVISION.
       P1.
<<         EXIT PROGRAM DISPLAY "AFTER".
           STOP RUN.
