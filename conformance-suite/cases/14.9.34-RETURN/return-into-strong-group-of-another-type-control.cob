      *>--- conformance-case
      *> id: return-into-strong-group-of-another-type-control
      *> rules: [2002-SR-14.8.32.2-4, 2014-SR-14.9.32.2-3,
      *>    SR-14.9.34.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> return-into-strong-group-of-another-type:
      *> the same program with the record area of the type T1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RTSTROC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RTSTRO.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR TYPE T1.
       WORKING-STORAGE SECTION.
       01 T1 IS TYPEDEF STRONG.
          05 A1 PIC 9(4).
       01 T2 IS TYPEDEF STRONG.
          05 A1 PIC 9(4).
       01 W TYPE T1.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SW ASCENDING KEY A1 OF SR
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           DISPLAY "DONE"
           STOP RUN.
       FEED.
           CONTINUE.
       DRAIN.
           RETURN SW INTO W AT END CONTINUE END-RETURN.
