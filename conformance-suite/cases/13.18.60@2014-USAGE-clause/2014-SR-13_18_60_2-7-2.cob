      *>--- conformance-case
      *> id: 2014-SR-13_18_60_2-7-2
      *> rules: [2014-SR-13.18.60.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.2 SR7 (USAGE clause). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2198 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR7PAC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SR7PAC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  W PIC 9(4) VALUE 1234.
       REPORT SECTION.
       RD  R.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9(4) PACKED-DECIMAL SOURCE W.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE D1.
           TERMINATE R.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
