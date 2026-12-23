      *>--- conformance-case
      *> id: 2014-SR-14_9_45_2-11
      *> rules: [2014-SR-14.9.45.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.45.2 SR11 (USE statement). A refusal: the rule
      *> forbids line 33 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2378 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014:14.9.45.2 SR11: "any control data item": WS-G2 controls
      *> R-2, not the report whose group the procedure names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "s11.rpt".
           SELECT RP2 ASSIGN TO "s112.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       FD  RP2 REPORT IS R-2.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           02 WS-GRP PIC 9 VALUE 1.
           02 WS-OTH PIC 9 VALUE 0.
       01  WS-X PIC X(5) VALUE "2,3,4".
       01  WS-G2 PIC 9 VALUE 1.
       01  WS-S PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R-1 CONTROL IS WS-GRP PAGE LIMIT IS 20 LINES.
       01  DET-A TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC 9 SOURCE IS WS-OTH.
       RD  R-2 CONTROL IS WS-G2 PAGE LIMIT IS 20 LINES.
       01  DET-B TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC 9 SOURCE IS WS-OTH.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR SECTION.
           USE BEFORE REPORTING DET-A.
       BR-P.
           MOVE 2 TO WS-G2.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           DISPLAY "GRP " WS-GRP
           STOP RUN.
