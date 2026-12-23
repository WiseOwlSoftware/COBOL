      *>--- conformance-case
      *> id: 2002-GR-9_1_12-T1_3
      *> rules: [2002-GR-9.1.12-T1.3, 2014-GR-9.1.12-T1.2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12 Table 1 row 3 (Files). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERMERR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "LOCKTEST"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON TFILE.
       IO-ERR-PARA.
           IF FUNCTION EXCEPTION-STATUS = "EC-I-O-PERMANENT-ERROR"
               DISPLAY "EC-I-O-PERMANENT-ERROR"
           ELSE
               DISPLAY "OTHER EXCEPTION"
           END-IF
           DISPLAY FS (1:1).
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "ABCDEFGHIJ" TO TREC
           WRITE TREC
           CLOSE TFILE WITH LOCK
           OPEN INPUT TFILE
           STOP RUN.
