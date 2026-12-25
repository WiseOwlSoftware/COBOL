      *>--- conformance-case
      *> id: random-as-computer-name-85
      *> rules: [1985-SR-IV.4.2.2.1-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb6714-length-as-computer-name-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1 SR2b: "The COBOL words LENGTH, RANDOM, and SUM
      *> may not be used as a system-name or as a user-defined word
      *> regardless of context". A computer-name is a system-name
      *> (§1985:VI.4.3.3 SR1), and the marked line writes RANDOM as one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RANCOMPNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
<<     SOURCE-COMPUTER. RANDOM.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "OK".
           STOP RUN.
