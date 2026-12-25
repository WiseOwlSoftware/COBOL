      *>--- conformance-case
      *> id: release-from-numeric-function-control
      *> rules: [2002-SR-14.8.30.2-2, 2014-SR-14.9.30.2-2,
      *>    SR-14.9.32.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> release-from-numeric-function:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLFUNC-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RLFUNC.srt".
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
           RELEASE SR FROM WS.
       DRAIN SECTION.
       D1.
           CONTINUE.
