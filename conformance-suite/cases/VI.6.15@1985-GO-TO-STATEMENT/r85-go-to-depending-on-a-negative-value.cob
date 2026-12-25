      *>--- conformance-case
      *> id: r85-go-to-depending-on-a-negative-value
      *> rules: [1985-GR-VI.6.15.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.15.4 GR3: "If the value of identifier-1 is anything
      *> other than the positive or unsigned integers 1, 2, ... , n,
      *> then no transfer occurs and control passes to the next
      *> statement in the normal sequence for execution."
      *> N is -1, then -2, then 2: only the last value transfers
      *> control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85GTNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC S9 VALUE -1.
       PROCEDURE DIVISION.
       P1.
           GO TO P2 P3 DEPENDING ON N.
           DISPLAY "NEXT STATEMENT 1".
           MOVE -2 TO N.
           GO TO P2 P3 DEPENDING ON N.
           DISPLAY "NEXT STATEMENT 2".
           MOVE 2 TO N.
           GO TO P2 P3 DEPENDING ON N.
           DISPLAY "NEXT STATEMENT 3".
       P2.
           DISPLAY "P2".
       P3.
           DISPLAY "P3".
           STOP RUN.
