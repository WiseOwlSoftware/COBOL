      *>--- conformance-case
      *> id: 2002-SR-14_8_45_2-10
      *> rules: [2002-SR-14.8.45.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.45.2 SR10 (USE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEBR10.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT 60
           HEADING 1
           FIRST DETAIL 3.
       01  RPT-HEAD TYPE REPORT HEADING LINE 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       01  DET-LINE TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       HEAD-DECL SECTION.
           USE BEFORE REPORTING RPT-HEAD.
       HEAD-PARA.
           DISPLAY "BEFORE HEAD".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           DISPLAY "AFTER INITIATE"
           GENERATE DET-LINE
           DISPLAY "AFTER GENERATE"
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
