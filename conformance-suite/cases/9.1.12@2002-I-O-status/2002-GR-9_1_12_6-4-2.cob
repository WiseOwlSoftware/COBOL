      *>--- conformance-case
      *> id: 2002-GR-9_1_12_6-4-2
      *> rules: [2002-GR-9.1.12.6-4, 2014-GR-9.1.12.6-4]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2014-A.3-26, 2014-A.3-29]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.6 GR4 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:9.1.12.6 GR4 b): REWRITE to a sequential file with a record not
      *> the size of the record replaced -> 44; a same-size REWRITE -> 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D6D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "gr91264.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS
               DEPENDING ON WS-LEN.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       01  WS-LEN PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE ALL "A" TO F-REC
           MOVE 7 TO WS-LEN
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           READ F
           MOVE ALL "B" TO F-REC
           MOVE 9 TO WS-LEN
           REWRITE F-REC
           DISPLAY "DIFF=" WS-FS
           CLOSE F
           OPEN I-O F
           READ F
           MOVE ALL "C" TO F-REC
           MOVE 7 TO WS-LEN
           REWRITE F-REC
           DISPLAY "SAME=" WS-FS
           CLOSE F
           STOP RUN.
