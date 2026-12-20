      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-15
      *> rules: [2002-GR-14.8.29.3-15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR15 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDGR15.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RDGR15F"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  R-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-STAT PIC XX.
       01  WS-ERR  PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RFILE.
       ERR-PARA.
           MOVE "Y" TO WS-ERR.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           PERFORM VARYING WS-KEY FROM 1 BY 1 UNTIL WS-KEY > 3
               MOVE "RECX" TO R-REC
               WRITE R-REC
           END-PERFORM
           CLOSE RFILE
           OPEN INPUT RFILE
           MOVE 5 TO WS-KEY
           READ RFILE
               INVALID KEY CONTINUE
           END-READ
           DISPLAY WS-STAT
           READ RFILE NEXT RECORD
           END-READ
           DISPLAY WS-STAT
           DISPLAY WS-ERR
           CLOSE RFILE
           STOP RUN.
