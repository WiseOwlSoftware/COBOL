      *>--- conformance-case
      *> id: return-file-not-sort-merge-control
      *> rules: [2002-SR-14.8.32.2-2, 2014-SR-14.9.32.2-1,
      *>    SR-14.9.34.3-1, 1985-SR-XI.4.3.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> return-file-not-sort-merge:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RTNSD-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RTNSD.srt".
           SELECT F ASSIGN TO "rtnsd.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
       FD  F.
       01  FR PIC X(4).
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
           RETURN SW AT END CONTINUE END-RETURN.
