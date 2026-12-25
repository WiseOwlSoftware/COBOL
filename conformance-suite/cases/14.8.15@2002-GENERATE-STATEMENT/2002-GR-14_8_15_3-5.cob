      *>--- conformance-case
      *> id: 2002-GR-14_8_15_3-5
      *> rules: [2002-GR-14.8.15.3-5, 2014-GR-14.9.15.3-1,
      *>    2014-GR-14.9.15.3-5, GR-14.9.16.4-1, 2002-GR-14.8.15.3-1,
      *>    GR-14.9.16.4-5]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.8.15.3 GR5 (GENERATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "GENRPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  CTL-KEY PIC X.
       REPORT SECTION.
       RD  RPT CONTROL IS CTL-KEY.
       01  DTL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(6) VALUE "DETAIL".
           05 COLUMN 8 PIC X SOURCE CTL-KEY.
       01  CFT TYPE CONTROL FOOTING CTL-KEY LINE PLUS 1.
           05 COLUMN 1 PIC X(7) VALUE "FOOTING".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING DTL.
       D1-P.
           DISPLAY "DETAIL " CTL-KEY.
       D2 SECTION.
           USE BEFORE REPORTING CFT.
       D2-P.
           DISPLAY "FOOTING".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPT-FILE
           MOVE "A" TO CTL-KEY
           INITIATE RPT
           GENERATE DTL
           GENERATE DTL
           MOVE "B" TO CTL-KEY
           GENERATE DTL
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
