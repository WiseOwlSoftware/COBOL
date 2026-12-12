      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-XIII_3_19_3-4
      *> rules: [1985-SR-XIII.3.19.3-4]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.19.3 SR4 (THE SUM CLAUSE). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6824 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSTCHK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC X VALUE "A".
       01  WS-B    PIC X VALUE "B".
       01  WS-AMT  PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT
           CONTROLS ARE FINAL WS-A WS-B.
       01  TYPE CONTROL FOOTING WS-A.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9(5) SUM WS-AMT RESET ON WS-B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE RPT.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIII_3_19_3-5
      *> rules: [1985-SR-XIII.3.19.3-5]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.19.3 SR5 (THE SUM CLAUSE). A refusal: the rule
      *> forbids line 24 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2145 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DTL TYPE DETAIL LINE NUMBER PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  TYPE CONTROL FOOTING FINAL LINE NUMBER PLUS 1.
           05  TOT COLUMN 1 PIC 9(5) SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           DISPLAY TOT OF PRT-FILE.
           TERMINATE RPT.
           CLOSE PRT-FILE.
           STOP RUN.
