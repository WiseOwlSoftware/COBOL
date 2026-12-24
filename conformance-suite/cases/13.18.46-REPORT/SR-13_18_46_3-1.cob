      *>--- conformance-case
      *> id: SR-13_18_46_3-1
      *> rules: [SR-13.18.46.3-1, 2014-SR-13.18.46.2-1]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.46.3 SR1 (REPORT clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTORD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORTS ARE REP-B REP-A.
       REPORT SECTION.
       RD  REP-A.
       01  DET-A TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "AAAAA".
       RD  REP-B.
       01  DET-B TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "BBBBB".
       PROCEDURE DIVISION.
       DECLARATIVES.
       A-SEC SECTION.
           USE BEFORE REPORTING DET-A.
       A-PARA.
           DISPLAY "REPORTING DET-A".
       B-SEC SECTION.
           USE BEFORE REPORTING DET-B.
       B-PARA.
           DISPLAY "REPORTING DET-B".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE REP-A REP-B
           GENERATE DET-B
           GENERATE DET-A
           TERMINATE REP-A REP-B
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
