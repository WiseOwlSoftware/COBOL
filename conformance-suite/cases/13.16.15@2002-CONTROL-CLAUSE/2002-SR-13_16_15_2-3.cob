      *>--- conformance-case
      *> id: 2002-SR-13_16_15_2-3
      *> rules: [2002-SR-13.16.15.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.15.2 SR3 (CONTROL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "CTLQ.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT1.
       WORKING-STORAGE SECTION.
       01  GRP-A.
           05  KEY-F PIC X.
       01  GRP-B.
           05  KEY-F PIC X.
       REPORT SECTION.
       RD  RPT1
           CONTROL IS KEY-F OF GRP-A.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X SOURCE IS KEY-F OF GRP-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "Z" TO KEY-F OF GRP-B
           OPEN OUTPUT RPT-FILE
           INITIATE RPT1
           MOVE "A" TO KEY-F OF GRP-A
           GENERATE DTL
           MOVE "B" TO KEY-F OF GRP-A
           GENERATE DTL
           TERMINATE RPT1
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
