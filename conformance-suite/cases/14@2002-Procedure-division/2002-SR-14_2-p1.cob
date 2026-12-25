      *>--- conformance-case
      *> id: 2002-SR-14_2-p1
      *> rules: [2002-SR-14.2-p1, 2014-GR-14.4.1-p1, 2014-GR-14.6.3-p3,
      *>    2014-GR-14.4.2-p1, 2002-GR-14.3.1-p1, 2002-GR-14.3.2-p1,
      *>    2002-GR-14.5.3-p3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.2 p1 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> expected lines are right: an at-end READ with no AT END phrase
      *> runs the USE procedure. But DISPLAY WS-COUNT shows an unedited
      *> numeric item, which breaks portability; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECLTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DECLTST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC XX.
       01 WS-COUNT PIC 9 VALUE 0.
       01 WS-COUNT-ED PIC Z.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       F1-ERR-PARA.
           ADD 1 TO WS-COUNT
           DISPLAY "DECLARATIVE " WS-FS.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
           READ F1
           MOVE WS-COUNT TO WS-COUNT-ED
           DISPLAY "AFTER READ " WS-FS " " WS-COUNT-ED
           CLOSE F1
           STOP RUN.
