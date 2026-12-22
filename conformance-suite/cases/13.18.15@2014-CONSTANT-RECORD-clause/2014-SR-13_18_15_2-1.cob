      *>--- conformance-case
      *> id: 2014-SR-13_18_15_2-1
      *> rules: [2014-SR-13.18.15.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.15.2 SR1 (CONSTANT RECORD clause). A refusal: the
      *> rule forbids line 13 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL0001 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The report section is not one of the two sections.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTANTRECORDREPORTSECTION.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "crrep.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS R-1.
       REPORT SECTION.
       RD R-1.
       01 DT CONSTANT RECORD TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
