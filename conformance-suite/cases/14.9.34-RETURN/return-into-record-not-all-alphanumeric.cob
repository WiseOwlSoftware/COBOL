      *>--- conformance-case
      *> id: return-into-record-not-all-alphanumeric
      *> rules: [2002-SR-14.8.32.2-3, 2014-SR-14.9.32.2-2,
      *>    SR-14.9.34.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: return-into-record-not-all-alphanumeric-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RTINTX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RTINTX.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
           05 SV PIC XX.
       01  SR-B PIC 9(6).
       WORKING-STORAGE SECTION.
       01 WS PIC X(6).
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
           CONTINUE.
       DRAIN SECTION.
       D1.
<<         RETURN SW INTO WS AT END CONTINUE END-RETURN.
