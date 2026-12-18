      *>--- conformance-case
      *> id: 2002-SR-13_16_44_2-1
      *> rules: [2002-SR-13.16.44.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.44.2 SR1 (REPORT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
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
           REPORTS ARE RPT-B RPT-A.
       WORKING-STORAGE SECTION.
       01  WS-VAL PIC X(5) VALUE "HELLO".
       REPORT SECTION.
       RD  RPT-A.
       01  DET-A TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) SOURCE WS-VAL.
       RD  RPT-B.
       01  DET-B TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT-A RPT-B
           GENERATE DET-A
           DISPLAY "A GENERATED"
           GENERATE DET-B
           DISPLAY "B GENERATED"
           TERMINATE RPT-B RPT-A
           CLOSE RPT-FILE
           DISPLAY "REPORTS DONE"
           STOP RUN.
