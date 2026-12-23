      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_18-legal-2
      *> rules: [2002-RV-15.5-T22.18, 2014-RV-15.6-T22.19]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 18 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXFC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFILE ASSIGN TO "EMPTYFILE2.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  INFILE.
       01  IN-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-INFO PIC X(40).
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INFILE.
       IO-ERR-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           IF FUNCTION EXCEPTION-FILE = "00"
               DISPLAY "BEFORE 00"
           ELSE
               DISPLAY "BEFORE WRONG"
           END-IF
           OPEN OUTPUT INFILE
           CLOSE INFILE
           OPEN INPUT INFILE
           READ INFILE
           MOVE FUNCTION EXCEPTION-FILE TO WS-INFO
           DISPLAY "[" WS-INFO(1:8) "]"
           DISPLAY FUNCTION LENGTH(FUNCTION EXCEPTION-FILE)
           CLOSE INFILE
           STOP RUN.
