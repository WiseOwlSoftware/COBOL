      *>--- conformance-case
      *> id: r85-cd-entry-without-period
      *> rules: [1985-SR-XIV.2.1.1-p1, 1985-FMT-XIV.2.2.2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-cd-entry-without-period-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.2.1.1 p1: "The entry itself is terminated by a
      *> period." The communication description entry of CIN has none:
      *> the level-number stands where the period is owed. Fails if the
      *> level-number of the record description ends the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CDNP.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
<<     01  IN-1 PIC X(87).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
