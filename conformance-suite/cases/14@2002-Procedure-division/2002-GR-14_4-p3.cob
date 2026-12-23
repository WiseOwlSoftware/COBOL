      *>--- conformance-case
      *> id: 2002-GR-14_4-p3
      *> rules: [2002-GR-14.4-p3, 2014-GR-14.5-p2, 2014-GR-14.5-p3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.4 p3 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability: the test DISPLAYs WS-COUNT, an unedited numeric
      *> item (PIC 9). It must be MOVEd to a numeric-edited item before
      *> DISPLAY. The USE logic itself is correct; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEDECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "USEDECL.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC XX.
       01 WS-COUNT PIC 9 VALUE 0.
       01 WS-COUNT-ED PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       F1-ERR-PARA.
           ADD 1 TO WS-COUNT
           DISPLAY "DECLARATIVE STATUS " WS-STAT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "REC1" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY "READ " F1-REC(1:4)
           READ F1
           MOVE WS-COUNT TO WS-COUNT-ED
           DISPLAY "AFTER EOF" WS-COUNT-ED
           CLOSE F1
           STOP RUN.
