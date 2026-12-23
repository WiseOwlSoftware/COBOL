      *>--- conformance-case
      *> id: 2014-SR-13_18_37_2-3
      *> rules: [2014-SR-13.18.37.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.37.2 SR3 (NEXT GROUP clause). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2284 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGSR3UNPAGEDNEXTPAGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "NG-SR3-U.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 CONTROL FINAL.
       01  DET TYPE DE NEXT GROUP NEXT PAGE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "X".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
