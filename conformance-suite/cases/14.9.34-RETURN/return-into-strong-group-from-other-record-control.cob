      *>--- conformance-case
      *> id: return-into-strong-group-from-other-record-control
      *> rules: [2002-SR-14.8.32.2-4, 2014-SR-14.9.32.2-3,
      *>    SR-14.9.34.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> return-into-strong-group-from-other-record:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RTSTR-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RTSTR.srt".
           SELECT F1 ASSIGN TO "RTSTR1.dat".
           SELECT F2 ASSIGN TO "RTSTR2.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR TYPE T1.
       FD  F1.
       01  R1 PIC X(6).
       FD  F2.
       01  R2 PIC X(6).
       WORKING-STORAGE SECTION.
       01 T1 IS TYPEDEF STRONG.
          05 A1 PIC 9(4).
       01 W TYPE T1.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY A1 OF SR
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           DISPLAY "DONE".
           STOP RUN.
       FEED SECTION.
       E1.
           CONTINUE.
       DRAIN SECTION.
       D1.
           RETURN SW INTO W AT END CONTINUE END-RETURN.
