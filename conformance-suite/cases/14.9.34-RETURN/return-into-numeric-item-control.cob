      *>--- conformance-case
      *> id: return-into-numeric-item-control
      *> rules: [2002-SR-14.8.32.2-3, 2014-SR-14.9.32.2-2,
      *>    SR-14.9.34.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> return-into-numeric-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RTINM-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RTINM.srt".
           SELECT F1 ASSIGN TO "RTINM1.dat".
           SELECT F2 ASSIGN TO "RTINM2.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
       01  SB PIC X(4).
       FD  F1.
       01  R1 PIC X(6).
       FD  F2.
       01  R2 PIC X(6).
       WORKING-STORAGE SECTION.
       01 W PIC 9(4).
       01 X PIC X(4).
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
           CONTINUE.
       DRAIN SECTION.
       D1.
           RETURN SW INTO X AT END CONTINUE END-RETURN.
