      *>--- conformance-case
      *> id: 2002-GR-9_1_2-p1-2
      *> rules: [2002-GR-9.1.2-p1, 2014-GR-9.1.2-p1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2014-A.3-26, 2014-A.3-29]
      *> source-format: fixed
      *>---
      *> §2002:9.1.2 p1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w4 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "gr912p1.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "ALPHA" TO F1-REC WRITE F1-REC
           MOVE "BRAVO" TO F1-REC WRITE F1-REC
           CLOSE F1
           OPEN I-O F1
           READ F1 DISPLAY F1-REC " " FS
           MOVE "AXXXX" TO F1-REC
           REWRITE F1-REC DISPLAY FS
           READ F1 DISPLAY F1-REC " " FS
           CLOSE F1
           OPEN INPUT F1
           READ F1 DISPLAY F1-REC
           READ F1 DISPLAY F1-REC
           CLOSE F1
           STOP RUN.
