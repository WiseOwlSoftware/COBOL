      *>--- conformance-case
      *> id: 2002-SR-13_16_14_2-5-2
      *> rules: [2002-SR-13.16.14.2-5, 2014-SR-13.18.14.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.14.2 SR5 (COLUMN clause). A refusal: the rule
      *> forbids line 21 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSR5.
      *> §2002:13.16.14.2 SR5: "The keyword IS shall not be specified
      *> if COLUMNS, COLS, or NUMBERS is specified." Line 21 breaks it.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 20 CHARACTERS
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       REPORT SECTION.
       RD  RPT.
       01  DETAIL-LINE TYPE DETAIL LINE PLUS 1.
           05 COLUMN NUMBER IS 3 PIC X(3) VALUE "ABC".
           05 COLS 8 PIC X VALUE "Z".
           05 COLUMNS IS 10 PIC X(2) VALUE "XY".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DETAIL-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
