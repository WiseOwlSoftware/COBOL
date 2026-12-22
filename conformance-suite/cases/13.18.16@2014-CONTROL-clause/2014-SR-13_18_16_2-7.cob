      *>--- conformance-case
      *> id: 2014-SR-13_18_16_2-7
      *> rules: [2014-SR-13.18.16.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.16.2 SR7 (CONTROL clause). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1699 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> A group with a dynamic-capacity table under it is a
      *> variable-length group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTROLDYNAMICCAPACITYGROUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ctldc.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 CG.
          05 CR OCCURS DYNAMIC CAPACITY IN CCAP FROM 1 TO 5.
             10 CX PIC X(3).
       01 FG.
          05 FR OCCURS 5.
             10 FX PIC X(3).
       REPORT SECTION.
       RD R-1 CONTROL IS CG.
       01 DT TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
