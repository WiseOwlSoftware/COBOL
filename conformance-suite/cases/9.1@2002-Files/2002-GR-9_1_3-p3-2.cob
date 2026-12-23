      *>--- conformance-case
      *> id: 2002-GR-9_1_3-p3-2
      *> rules: [2002-GR-9.1.3-p3, 2014-GR-9.1.3-p3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.3 p3 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w4 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "gr913p3a.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           DISPLAY "OUTER OPEN " FS
           CALL "INI"
           MOVE "OUT1" TO R
           WRITE R
           DISPLAY "OUTER WRITE " FS
           CLOSE F
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "gr913p3b.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS2 PIC XX.
       PROCEDURE DIVISION.
           MOVE "IN01" TO R2
           WRITE R2
           DISPLAY "INNER WRITE UNOPENED " FS2
           OPEN OUTPUT F
           DISPLAY "INNER OPEN " FS2
           CLOSE F
           GOBACK.
       END PROGRAM INI.
       END PROGRAM OUTI.
