      *>--- conformance-case
      *> id: 2002-SR-13_16_15_2-6
      *> rules: [2002-SR-13.16.15.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.15.2 SR6 (CONTROL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLOVL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  KEYREC.
           05  K-MAJ        PIC X.
           05  K-MIN        PIC X.
       01  KEY-ALL REDEFINES KEYREC PIC XX.
       01  MIN-CNT          PIC 9 VALUE 0.
       01  MAJ-CNT          PIC 9 VALUE 0.
       REPORT SECTION.
       RD  RPT
           CONTROLS ARE K-MAJ KEY-ALL.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1     PIC XX SOURCE KEY-ALL.
       01  CF-MIN TYPE CONTROL FOOTING KEY-ALL LINE PLUS 1.
           05  COLUMN 1     PIC X(3) VALUE "MIN".
       01  CF-MAJ TYPE CONTROL FOOTING K-MAJ LINE PLUS 1.
           05  COLUMN 1     PIC X(3) VALUE "MAJ".
       PROCEDURE DIVISION.
       DECLARATIVES.
       MIN-SEC SECTION.
           USE BEFORE REPORTING CF-MIN.
       MIN-PARA.
           ADD 1 TO MIN-CNT
           DISPLAY "MIN " MIN-CNT.
       MAJ-SEC SECTION.
           USE BEFORE REPORTING CF-MAJ.
       MAJ-PARA.
           ADD 1 TO MAJ-CNT
           DISPLAY "MAJ " MAJ-CNT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           MOVE "AA" TO KEY-ALL
           GENERATE DET
           MOVE "AB" TO KEY-ALL
           GENERATE DET
           MOVE "BB" TO KEY-ALL
           GENERATE DET
           TERMINATE RPT
           CLOSE REPORT-FILE
           STOP RUN.
