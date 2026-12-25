      *>--- conformance-case
      *> id: GR-14_9_46_4-4
      *> rules: [GR-14.9.46.4-4, SR-14.9.46.3-3]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.46.4 GR4 (TERMINATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> SR3 bars a TERMINATE of more than one report-name in "an
      *> exception checking PERFORM statement" only; TERMINATE R2 R1
      *> stands in none. Fails if every such TERMINATE is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TERMORD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORTS ARE R1 R2.
       REPORT SECTION.
       RD  R1.
       01  R1-DT TYPE DETAIL.
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(5) VALUE "R1-DT".
       01  R1-RF TYPE REPORT FOOTING.
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(5) VALUE "R1-RF".
       RD  R2.
       01  R2-DT TYPE DETAIL.
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(5) VALUE "R2-DT".
       01  R2-RF TYPE REPORT FOOTING.
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(5) VALUE "R2-RF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING R1-RF.
       D1-P.
           DISPLAY "R1 FOOTING".
       D2 SECTION.
           USE BEFORE REPORTING R2-RF.
       D2-P.
           DISPLAY "R2 FOOTING".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPT-FILE
           INITIATE R1 R2
           GENERATE R1-DT
           GENERATE R2-DT
           TERMINATE R2 R1
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
