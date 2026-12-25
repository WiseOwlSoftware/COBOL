      *>--- conformance-case
      *> id: return-into-strong-group-from-other-record
      *> rules: [2002-SR-14.8.32.2-4, 2014-SR-14.9.32.2-3,
      *>    SR-14.9.34.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: return-into-strong-group-from-other-record-control
      *>---
      *> The leg of §2002:14.8.32.2 SR4, §2014:14.9.32.2 SR3,
      *> §2023:14.9.34.3 SR3: the one record area is no strongly-typed
      *> group of the type of identifier-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RTSTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RTSTR.srt".
           SELECT F1 ASSIGN TO "RTSTR1.dat".
           SELECT F2 ASSIGN TO "RTSTR2.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 A1 PIC 9(4).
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
<<         RETURN SW INTO W AT END CONTINUE END-RETURN.
