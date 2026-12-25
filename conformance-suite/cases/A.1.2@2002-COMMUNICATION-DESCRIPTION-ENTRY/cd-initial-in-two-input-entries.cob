      *>--- conformance-case
      *> id: cd-initial-in-two-input-entries
      *> rules: [2002-SR-A.1.2.2-2, 1985-SR-XIV.2.2.3-2]
      *> flag: {kind: syntax, at: [85, 2002],
      *>     conflict: "the two CD entries, each of which specifies
      *>       INITIAL"}
      *> control: cd-initial-two-inputs-refusal-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR2: "Within a single program, the INITIAL
      *> clause may be specified in only one CD entry." The marked
      *> entries break it: two input CD entries both specify INITIAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4CDJT.
       DATA DIVISION.
       COMMUNICATION SECTION.
<<     CD CIN FOR INITIAL INPUT.
       01 R1 PIC X(87).
<<     CD C2 FOR INITIAL INPUT.
       01 R2 PIC X(87).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
