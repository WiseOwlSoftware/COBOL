      *>--- conformance-case
      *> id: release-from-alphabetic-sender-to-numeric
      *> rules: [2002-SR-14.8.30.2-3, 2014-SR-14.9.30.2-3,
      *>    SR-14.9.32.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: release-from-alphabetic-sender-to-numeric-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLALPH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RLALPH.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR PIC 9(6).
       WORKING-STORAGE SECTION.
       01 WA PIC A(6) VALUE "ABCDEF".
       01 WN6 PIC 9(6) VALUE 1.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY SR
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           DISPLAY "DONE".
           STOP RUN.
       FEED SECTION.
       F1.
           CONTINUE.
<<         RELEASE SR FROM WA.
       DRAIN SECTION.
       D1.
           CONTINUE.
