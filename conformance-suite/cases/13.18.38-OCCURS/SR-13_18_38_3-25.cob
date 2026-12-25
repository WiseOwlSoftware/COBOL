      *>--- conformance-case
      *> id: SR-13_18_38_3-25
      *> rules: [SR-13.18.38.3-25, 2014-FMT-13.18.38.1,
      *>    2014-SR-13.18.38.2-25, 2014-SR-8.10-T1.67, SR-8.10-T3.20]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR25 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.38.3 SR25) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STEPW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "STEPW.RPT"
               ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 OCCURS 3 STEP 4 PIC X(3) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "STEP ACCEPTED"
           STOP RUN.
