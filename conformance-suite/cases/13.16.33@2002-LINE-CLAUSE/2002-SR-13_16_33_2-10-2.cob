      *>--- conformance-case
      *> id: 2002-SR-13_16_33_2-10-2
      *> rules: [2002-SR-13.16.33.2-10, 2014-SR-13.18.35.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.33.2 SR10 (LINE clause). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2199 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MLX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS R1.
       REPORT SECTION.
       RD  R1
           PAGE LIMIT IS 20 LINES.
       01  DTL TYPE IS DETAIL.
           05  LINE 3 5 ON NEXT PAGE.
               10  COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           GENERATE DTL
           TERMINATE R1
           CLOSE RPT-FILE
           DISPLAY "RAN"
           STOP RUN.
