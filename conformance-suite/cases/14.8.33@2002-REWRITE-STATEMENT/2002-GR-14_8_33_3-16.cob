      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-16
      *> rules: [2002-GR-14.8.33.3-16, 2014-GR-14.9.33.3-13,
      *>    2014-GR-9.1.7.1-p2, 2014-GR-14.9.33.3-16]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2014-A.3-26, 2014-A.3-29]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.33.3 GR16 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWSIZE44.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "RWSIZE44.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE
           RECORD IS VARYING IN SIZE FROM 10 TO 20 CHARACTERS.
       01  REC-SHORT          PIC X(10).
       01  REC-LONG           PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-STAT            PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON TFILE.
       IO-ERR-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-P.
           OPEN OUTPUT TFILE
           MOVE "AAAAAAAAAA" TO REC-SHORT
           WRITE REC-SHORT
           CLOSE TFILE
           OPEN I-O TFILE
           READ TFILE
           MOVE ALL "X" TO REC-LONG
           REWRITE REC-LONG
           DISPLAY WS-STAT
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE
           DISPLAY REC-SHORT
           CLOSE TFILE
           STOP RUN.
