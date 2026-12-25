      *>--- conformance-case
      *> id: SR-8_4_2_2_3-10
      *> rules: [SR-8.4.2.2.3-10, 2014-SR-8.4.1.1.2-10,
      *>    2014-SR-8.4.1.1.2-3, GR-8.4.3.15.4-1,
      *>    2002-GR-8.4.2.14.3-1, 2002-SR-8.4.1.1.2-3, SR-8.4.2.2.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.2.3 SR10 (Qualification). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGCTRQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORTS ARE RPT-A RPT-B.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9(4).
       01  WS-B PIC 9(4).
       01  WS-A-E PIC ZZZ9.
       01  WS-B-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT-A PAGE LIMIT IS 60 LINES.
       01  DETAIL-A TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "AAAAA".
       RD  RPT-B PAGE LIMIT IS 60 LINES.
       01  DETAIL-B TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "BBBBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT-A RPT-B
           MOVE 5 TO PAGE-COUNTER OF RPT-B
           ADD 2 TO PAGE-COUNTER IN RPT-A
           MOVE PAGE-COUNTER OF RPT-A TO WS-A
           MOVE PAGE-COUNTER IN RPT-B TO WS-B
           MOVE WS-A TO WS-A-E
           DISPLAY "A=" WS-A-E
           MOVE WS-B TO WS-B-E
           DISPLAY "B=" WS-B-E
           TERMINATE RPT-A RPT-B
           CLOSE RPT-FILE
           STOP RUN.
