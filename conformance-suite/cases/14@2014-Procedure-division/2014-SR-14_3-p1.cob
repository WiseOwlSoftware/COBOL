      *>--- conformance-case
      *> id: 2014-SR-14_3-p1
      *> rules: [2014-SR-14.3-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.3 p1 (Procedure division). A refusal: the rule forbids
      *> line 21 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL5506 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3NOEND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "D3NOEND.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-P.
           DISPLAY "D".
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "MAIN".
           STOP RUN.
       END PROGRAM D3NOEND.
