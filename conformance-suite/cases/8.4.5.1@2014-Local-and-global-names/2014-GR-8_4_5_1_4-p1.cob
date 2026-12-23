      *>--- conformance-case
      *> id: 2014-GR-8_4_5_1_4-p1
      *> rules: [2014-GR-8.4.5.1.4-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.5.1.4 p1 (Local and global names). A refusal: the
      *> rule forbids line 25 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2729 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r28 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLLINE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "c.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       REPORT SECTION.
       RD R1.
       01 D1 TYPE DETAIL LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           CALL "CLLINEI".
           DISPLAY "RAN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLLINEI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(9).
       PROCEDURE DIVISION.
           MOVE LINE-COUNTER OF R1 TO W.
           EXIT PROGRAM.
       END PROGRAM CLLINEI.
       END PROGRAM CLLINE.
