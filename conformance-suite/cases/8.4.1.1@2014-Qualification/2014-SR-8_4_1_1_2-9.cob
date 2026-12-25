      *>--- conformance-case
      *> id: 2014-SR-8_4_1_1_2-9
      *> rules: [2014-SR-8.4.1.1.2-9, 2002-SR-8.4.1.1.2-7,
      *>    SR-8.4.2.2.3-9, 2002-SR-8.4.1.1-6]
      *> requires: [A.4.11]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-8_4_1_1_2-9-control
      *>---
      *> §2014:8.4.1.1.2 SR9 (Qualification). A refusal: the rule
      *> forbids line 27 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2729 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCUNQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "LCUNQa.txt".
           SELECT P2 ASSIGN TO "LCUNQb.txt".
       DATA DIVISION.
       FILE SECTION.
       FD P1 REPORT IS R1.
       FD P2 REPORT IS R2.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 99 VALUE 0.
       01 WS-NE PIC Z9.
       REPORT SECTION.
       RD R1 PAGE LIMIT IS 30 LINES.
       01 D1 TYPE DETAIL LINE PLUS 1.
           02 COLUMN 1 PIC X VALUE "1".
       RD R2 PAGE LIMIT IS 30 LINES.
       01 D2 TYPE DETAIL LINE PLUS 1.
           02 COLUMN 1 PIC X VALUE "2".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT P1 P2.
           INITIATE R1 R2.
           GENERATE D1.
<<         MOVE LINE-COUNTER TO WS-N.
           MOVE WS-N TO WS-NE.
           DISPLAY "N=" WS-NE.
           TERMINATE R1 R2.
           CLOSE P1 P2.
           STOP RUN.
