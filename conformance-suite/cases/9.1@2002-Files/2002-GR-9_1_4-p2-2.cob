      *>--- conformance-case
      *> id: 2002-GR-9_1_4-p2-2
      *> rules: [2002-GR-9.1.4-p2, 2014-GR-8.6.3-p1, 2014-GR-8.6.3-p3,
      *>    2014-GR-8.6.3-p7, 2014-GR-9.1.4-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.4 p2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w4 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "PLAINP"
           CALL "PLAINP"
           CANCEL "PLAINP"
           CALL "PLAINP"
           CALL "INITP"
           CALL "INITP"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLAINP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "gr914p2a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           DISPLAY "PLAIN " FS
           GOBACK.
       END PROGRAM PLAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITP IS INITIAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "gr914p2b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD G.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT G
           DISPLAY "INIT " FS
           GOBACK.
       END PROGRAM INITP.
