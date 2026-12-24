      *>--- conformance-case
      *> id: GR-9_1_13_7-3
      *> rules: [GR-9.1.13.7-3]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.1.13.7 GR3 (I-O status). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOS43.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "IOS43.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       F-ERR-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "AAAAAAAAAA" TO R
           WRITE R
           CLOSE F
           OPEN I-O F
           MOVE "XXXXXXXXXX" TO R
           REWRITE R
           DISPLAY "REWRITE-NO-READ " FS
           READ F
           DISPLAY "READ " FS
           MOVE "BBBBBBBBBB" TO R
           REWRITE R
           DISPLAY "REWRITE-AFTER-READ " FS
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "CONTENT " R
           CLOSE F
           STOP RUN.
