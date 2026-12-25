      *>--- conformance-case
      *> id: release-from-integer-function
      *> rules: [1985-SR-XI.4.2.3-3]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: release-from-integer-function-control
      *>---
      *> The leg of §1985:XI.4.2.3 SR3: identifier-1 is a
      *> function-identifier of an integer function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLFNL.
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
<<         RELEASE SR FROM FUNCTION LENGTH(X).
       DRAIN SECTION.
       D1.
           CONTINUE.
