      *>--- conformance-case
      *> id: stop-run-not-last-in-a-sentence
      *> rules: [SR-14.9.42.3-1, 2014-SR-14.9.38.2-1,
      *>    2002-SR-14.8.38.2-1, 1985-SR-VI.6.24.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: stop-run-not-last-in-a-sentence-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.42.3 SR1: "The STOP statement shall be specified only
      *> as the last statement in any discreet block of code."
      *> The older texts say it of a sequence of imperative statements
      *> within a sentence. The sentence here is in no other statement,
      *> and a DISPLAY follows the STOP RUN. A compiler that looks only
      *> at the statements inside an IF accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPSENT.
       PROCEDURE DIVISION.
       MAIN-P.
<<         STOP RUN DISPLAY "B".
