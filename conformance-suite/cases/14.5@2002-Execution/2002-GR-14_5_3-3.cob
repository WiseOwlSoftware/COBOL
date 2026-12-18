      *>--- conformance-case
      *> id: 2002-GR-14_5_3-3
      *> rules: [2002-GR-14.5.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.3 GR3 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECLTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "DECLTST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD TFILE.
       01 TREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC XX.
       01 WS-CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON TFILE.
       ERR-PARA.
           ADD 1 TO WS-CNT
           DISPLAY "DECL " WS-STAT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "ABC" TO TREC
           WRITE TREC
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE
           DISPLAY "READ1 " TREC(1:3)
           READ TFILE
           DISPLAY "AFTER READ2 " WS-CNT
           CLOSE TFILE
           STOP RUN.
