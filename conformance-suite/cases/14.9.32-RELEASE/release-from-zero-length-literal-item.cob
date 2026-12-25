      *>--- conformance-case
      *> id: release-from-zero-length-literal-item
      *> rules: [2014-SR-14.9.30.2-4, SR-14.9.32.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: release-from-zero-length-literal-item-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLZERO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RLZERO.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
           05 SV PIC XX.
       WORKING-STORAGE SECTION.
       01 WS PIC X(6) VALUE "ABCDEF".
       01 WN PIC 9V9 VALUE 1.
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
           MOVE ZERO TO SK.
<<         RELEASE SR FROM "".
       DRAIN SECTION.
       D1.
           CONTINUE.
