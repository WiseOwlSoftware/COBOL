      *>--- conformance-case
      *> id: 2002-GR-14_5_3-3
      *> rules: [2002-GR-14.5.3-3, 2014-GR-14.6.3-1, 2014-GR-14.6.3-3,
      *>    2002-GR-14.5.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.3 GR3 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: The program
      *> DISPLAYs WS-CNT, an unedited numeric PIC 9 item, which the
      *> portability rules forbid. Everything else holds: the at-end
      *> READ runs the USE ERROR declarative, then returns; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
       01 WS-CNT-ED PIC Z.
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
           MOVE WS-CNT TO WS-CNT-ED
           DISPLAY "AFTER READ2 " WS-CNT-ED
           CLOSE TFILE
           STOP RUN.
