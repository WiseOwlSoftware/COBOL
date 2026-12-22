      *>--- conformance-case
      *> id: 2014-SR-13_18_27_2-3-4
      *> rules: [2014-SR-13.18.27.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.27.2 SR3 (GLOBAL clause). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0897 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Refused: USE ON a file whose FD is not GLOBAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d3.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       PROCEDURE DIVISION.
           CALL "INNER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER ERROR PROCEDURE ON F.
       D-1.
           DISPLAY "ERR".
       END DECLARATIVES.
       M SECTION.
       M-1.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
