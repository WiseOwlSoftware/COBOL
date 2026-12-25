      *>--- conformance-case
      *> id: rollback-in-sort-input-procedure
      *> rules: [SR-14.9.36.3-2]
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: rollback-in-sort-input-procedure-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBSORT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "rbsort.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY SK
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           DISPLAY "DONE".
           STOP RUN.
       FEED SECTION.
       F1.
<<         ROLLBACK.
       DRAIN SECTION.
       D1.
           CONTINUE.
