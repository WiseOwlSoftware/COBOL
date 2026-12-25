      *>--- conformance-case
      *> id: 2002-GR-9_1_12-T1_2
      *> rules: [2002-GR-9.1.12-T1.2, 2014-GR-9.1.12-p4,
      *>    2014-GR-9.1.12-T1.1, 2002-GR-9.1.12-p4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12 Table 1 row 2 (Files). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TINVKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RFILE01"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RFILE.
       ERR-PARA.
           IF FUNCTION EXCEPTION-STATUS = "EC-I-O-INVALID-KEY"
               DISPLAY "EC-I-O-INVALID-KEY " WS-STAT(1:1)
           ELSE
               DISPLAY "OTHER " WS-STAT
           END-IF.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           MOVE 1 TO WS-KEY
           MOVE "AAAAAAAAAA" TO RREC
           WRITE RREC
           CLOSE RFILE
           OPEN INPUT RFILE
           MOVE 5 TO WS-KEY
           READ RFILE
           CLOSE RFILE
           STOP RUN.
