      *>--- conformance-case
      *> id: release-from-integer-function-control
      *> rules: [1985-SR-XI.4.2.3-3]
      *> accept: [85]
      *> source-format: fixed
      *> requires: [intrinsic-function-module]
      *>---
      *> The control of
      *> release-from-integer-function:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLFNL-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RLFNL.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "1234".
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY SK
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           DISPLAY "DONE".
           STOP RUN.
       FEED SECTION.
       E1.
           RELEASE SR FROM FUNCTION UPPER-CASE(X).
       DRAIN SECTION.
       D1.
           CONTINUE.
