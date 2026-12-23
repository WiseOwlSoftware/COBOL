      *>--- conformance-case
      *> id: 2014-GR-8_4_5_1_1-p2
      *> rules: [2014-GR-8.4.5.1.1-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.5.1.1 p2 (Local and global names). A refusal: the
      *> rule forbids line 27 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1639 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r28 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:8.4.5.1.1: a record-name without GLOBAL is local.
      *> Replaces the adjudicator draft, which used the record of a file
      *> that is not open.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "f1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(4).
       PROCEDURE DIVISION.
       OP.
           OPEN OUTPUT F1.
           CALL "INN".
           CLOSE F1.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "INNER".
       PROCEDURE DIVISION.
       IP.
           MOVE "ABCD" TO F1-REC.
           DISPLAY W.
           EXIT PROGRAM.
       END PROGRAM INN.
       END PROGRAM OUTP.
