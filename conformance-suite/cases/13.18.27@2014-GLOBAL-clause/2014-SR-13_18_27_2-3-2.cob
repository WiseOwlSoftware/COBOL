      *>--- conformance-case
      *> id: 2014-SR-13_18_27_2-3-2
      *> rules: [2014-SR-13.18.27.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.27.2 SR3 (GLOBAL clause). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Refused: READ of a file whose FD is not GLOBAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL F ASSIGN TO "d3.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       PROCEDURE DIVISION.
           OPEN INPUT F
           CALL "INNER"
           DISPLAY "OK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           READ F AT END CONTINUE END-READ
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
