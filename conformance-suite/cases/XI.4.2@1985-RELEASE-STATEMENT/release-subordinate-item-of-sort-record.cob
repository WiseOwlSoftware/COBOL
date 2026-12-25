      *>--- conformance-case
      *> id: release-subordinate-item-of-sort-record
      *> rules: [2002-SR-14.8.30.2-1, 2014-SR-14.9.30.2-1,
      *>    SR-14.9.32.3-1, 1985-SR-XI.4.2.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: release-subordinate-item-of-sort-record-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLSUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RLSUB.srt".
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
<<         RELEASE SK.
       DRAIN SECTION.
       D1.
           CONTINUE.
