      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-13-legal
      *> rules: [2002-SR-14.8.47.2-13, 2014-SR-14.9.47.2-13]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-21, 2014-A.3-31, 2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.2 SR13 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability: the program DISPLAYs WS-LC, an unedited numeric
      *> item (PIC 99); it must go through a numeric-edited item.
      *> LINAGE-COUNTER values 1,3,6,7 are right; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINWR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "LINOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 20 LINES.
       01  PRT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-LC PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           MOVE LINAGE-COUNTER TO WS-LC
           DISPLAY "LC=" WS-LC
           MOVE "LINE A" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 2 LINES
           MOVE LINAGE-COUNTER TO WS-LC
           DISPLAY "LC=" WS-LC
           MOVE "LINE B" TO PRT-REC
           WRITE PRT-REC BEFORE ADVANCING 3 LINES
           MOVE LINAGE-COUNTER TO WS-LC
           DISPLAY "LC=" WS-LC
           MOVE "LINE C" TO PRT-REC
           WRITE PRT-REC
           MOVE LINAGE-COUNTER TO WS-LC
           DISPLAY "LC=" WS-LC
           CLOSE PRT-FILE
           STOP RUN.
