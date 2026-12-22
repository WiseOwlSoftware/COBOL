      *>--- conformance-case
      *> id: 2014-SR-13_18_27_2-3-5
      *> rules: [2014-SR-13.18.27.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.27.2 SR3 (GLOBAL clause). A refusal: the rule
      *> forbids line 39 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Refused: SORT USING a file whose FD is not GLOBAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d3.dat" ORGANIZATION SEQUENTIAL.
           SELECT O ASSIGN TO "d3o.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       FD O IS GLOBAL.
       01 OR1 PIC X(4).
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "BBBB" TO R
           WRITE R
           MOVE "AAAA" TO R
           WRITE R
           CLOSE F
           CALL "INNER"
           OPEN INPUT O
           READ O
           DISPLAY OR1
           CLOSE O
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S2 ASSIGN TO "d3b.srt".
       DATA DIVISION.
       FILE SECTION.
       SD S2.
       01 SR2 PIC X(4).
       PROCEDURE DIVISION.
           SORT S2 ON ASCENDING KEY SR2 USING F GIVING O
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
