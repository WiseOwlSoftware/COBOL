      *>--- conformance-case
      *> id: release-from-user-numeric-function-control
      *> rules: [2002-SR-14.8.30.2-2, 2014-SR-14.9.30.2-2,
      *>    SR-14.9.32.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of release-from-user-numeric-function: the function
      *> is alphanumeric, and the record holds its value.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. M1031RFCF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X(3).
       PROCEDURE DIVISION RETURNING RES.
       F-P.
           MOVE "1BC" TO RES
           GOBACK.
       END FUNCTION M1031RFCF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031RFC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION M1031RFCF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "m1031rfc.srt".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SF-REC.
          05 SF-K PIC 9.
          05 SF-D PIC X(2).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SF ON ASCENDING KEY SF-K
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           STOP RUN.
       FEED SECTION.
       F1.
           RELEASE SF-REC FROM M1031RFCF.
       DRAIN SECTION.
       D1.
           RETURN SF AT END DISPLAY "NO RECORD" END-RETURN
           DISPLAY SF-REC.
       END PROGRAM M1031RFC.
