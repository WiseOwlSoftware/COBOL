      *>--- conformance-case
      *> id: 2014-GR-12_4_4_3-3-2
      *> rules: [2014-GR-12.4.4.3-3, 2014-GR-13.4.4-p2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.3 GR3 (File control entry). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB673A1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN USING FNAME
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS EXT-ST.
           SELECT OPTIONAL CHKB ASSIGN TO "pb673b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-CK.
           SELECT OPTIONAL CHKA ASSIGN TO "pb673a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-CK.
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL.
       01  F-REC PIC X(5).
       FD  CHKB.
       01  CHKB-REC PIC X(5).
       FD  CHKA.
       01  CHKA-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  FNAME  PIC X(20) VALUE "pb673a.dat".
       01  WS-CK  PIC XX.
       01  EXT-ST IS EXTERNAL PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB673B1".
           OPEN OUTPUT F.
           DISPLAY "OPEN=" EXT-ST.
           MOVE "AAAAA" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN INPUT CHKB.
           DISPLAY "CHKB=" WS-CK.
           CLOSE CHKB.
           OPEN INPUT CHKA.
           DISPLAY "CHKA=" WS-CK.
           CLOSE CHKA.
           OPEN INPUT F.
           READ F.
           DISPLAY "READA=" F-REC.
           CLOSE F.
           STOP RUN.
       END PROGRAM PB673A1.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB673B1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN USING FNAME
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS EXT-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL.
       01  F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  FNAME  PIC X(20) VALUE "pb673b.dat".
       01  EXT-ST IS EXTERNAL PIC XX.
       PROCEDURE DIVISION.
       BMAIN.
           GOBACK.
       END PROGRAM PB673B1.
