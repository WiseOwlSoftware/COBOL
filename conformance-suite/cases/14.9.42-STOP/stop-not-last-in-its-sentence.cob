      *>--- conformance-case
      *> id: stop-not-last-in-its-sentence
      *> rules: [SR-14.9.42.3-1, 2014-SR-14.9.38.2-1,
      *>    2002-SR-14.8.38.2-1, 1985-SR-VI.6.24.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: stop-not-last-in-its-sentence-control
      *> source-format: fixed
      *>---
      *> §2014:14.9.38.2 SR1 (§2002:14.8.38.2 SR1): "If a STOP
      *> statement appears in a consecutive sequence of imperative
      *> statements within a sentence, it shall appear as the last
      *> statement in that sequence." In 2023 the rule is
      *> §2023:14.9.42.3 SR1. The sequence of the marked line is a
      *> sentence of the paragraph, and no phrase of a conditional
      *> statement. Fails if the place of STOP is examined only in such
      *> phrases.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STPOUTR.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FIRST".
<<         STOP RUN DISPLAY "SECOND".
