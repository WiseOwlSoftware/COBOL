      *>--- conformance-case
      *> id: 2002-SR-13_16_15_2-6
      *> rules: [2002-SR-13.16.15.2-6, 2014-SR-13.18.16.2-6,
      *>    2014-FMT-13.18.16.1, 2014-GR-13.18.16.3-3, SR-13.18.16.3-6,
      *>    2002-FMT-13.16.15.1, 2002-GR-13.16.15.3-3, GR-13.18.16.4-3]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.15.2 SR6 (CONTROL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Overlapping operands are allowed: "may, however, refer to ...
      *> overlapping data items". But the test DISPLAYs MIN-CNT and
      *> MAJ-CNT, unedited numeric items, against the suite's rules; by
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
       01  CNT-ED           PIC Z.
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
           MOVE MIN-CNT TO CNT-ED
           DISPLAY "MIN " CNT-ED.
       MAJ-SEC SECTION.
           USE BEFORE REPORTING CF-MAJ.
       MAJ-PARA.
           ADD 1 TO MAJ-CNT
           MOVE MAJ-CNT TO CNT-ED
           DISPLAY "MAJ " CNT-ED.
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
