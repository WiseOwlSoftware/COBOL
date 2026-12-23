      *>--- conformance-case
      *> id: 2002-RV-15_24_2-1-2
      *> rules: [2002-RV-15.24.2-1, 2014-RV-15.26.2-1,
      *>    2014-GR-14.6.12.1-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.24.2 RV1 (EXCEPTION-FILE-N function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXFNL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFILE ASSIGN TO "NOSUCHF.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  INFILE.
       01  IN-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE SPACES.
       01  WS-LEN  PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INFILE.
       IO-ERR-PARA.
           MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-FILE-N) TO WS-LEN
           DISPLAY "ERR-LEN=" WS-LEN
           STOP RUN.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-FILE-N) TO WS-LEN
           DISPLAY "NONE-LEN=" WS-LEN
           OPEN INPUT INFILE
           DISPLAY "NO DECLARATIVE"
           STOP RUN.
