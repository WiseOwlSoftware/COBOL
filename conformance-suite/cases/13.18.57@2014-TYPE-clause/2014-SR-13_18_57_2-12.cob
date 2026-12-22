      *>--- conformance-case
      *> id: 2014-SR-13_18_57_2-12
      *> rules: [2014-SR-13.18.57.2-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.57.2 SR12 (TYPE clause). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL9501 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2014SR131857212.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "D2014SR131857212.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       REPORT SECTION.
       RD  R PAGE 80 COLUMNS.
       01  PH1 TYPE PH LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "PH1".
       01  DE1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DE1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DE1.
           TERMINATE R.
           CLOSE PRT.
           STOP RUN.
