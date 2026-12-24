      *>--- conformance-case
      *> id: 2002-GR-9_1_12-8
      *> rules: [2002-GR-9.1.12-8, 2014-GR-9.1.12-8]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24, 2014-A.4.6]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12 GR8 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHR61.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SHRFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "SHRFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       FD F2.
       01 R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F2-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F2.
       F2-ERR-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "ABCDEFGHIJ" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT SHARING WITH NO OTHER F1
           OPEN INPUT F2
           DISPLAY "S2=" S2
           CLOSE F1
           STOP RUN.
