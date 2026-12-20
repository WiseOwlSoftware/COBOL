      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_19-legal
      *> rules: [2002-RV-15.5-T22.19]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 19 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXFILEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFILE ASSIGN TO "NOSUCHFILE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  INFILE.
       01  IN-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INFILE.
       IO-ERR-PARA.
           MOVE "Y" TO WS-FLAG.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN INPUT INFILE
           DISPLAY "STATUS " WS-STAT
           IF WS-FLAG = "Y"
               DISPLAY "DECLARATIVE RAN"
           END-IF
           IF FUNCTION EXCEPTION-FILE-N (1:2) = N"35"
               DISPLAY "EXCEPTION-FILE-N STATUS 35"
           ELSE
               DISPLAY "EXCEPTION-FILE-N WRONG"
           END-IF
           STOP RUN.
