      *>--- conformance-case
      *> id: release-record-of-an-fd-file-control
      *> rules: [1985-SR-XI.4.2.3-1, 2002-SR-14.8.30.2-1,
      *>    2014-SR-14.9.30.2-1, SR-14.9.32.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> release-record-of-an-fd-file:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLSFD-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "rlsfd.srt".
           SELECT F ASSIGN TO "rlsfd.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR PIC 9(4).
       FD  F.
       01  FR PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           SORT SW ASCENDING KEY SR
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
       FEED SECTION.
       FEED-PARA.
           MOVE 12 TO SR FR.
           RELEASE SR.
       DRAIN SECTION.
       DRAIN-PARA.
           RETURN SW AT END DISPLAY "NO RECORD".
           IF SR = 12 DISPLAY "RELEASED".
