      *>--- conformance-case
      *> id: 2002-GR-8_5_1_1-p1
      *> rules: [2002-GR-8.5.1.1-p1, 2014-GR-8.5.1.1-p2, GR-8.5.1.2-p2,
      *>    2002-GR-8.5.1.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.5.1.1 p1 (Computer independent data description). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Portability: the program DISPLAYs WS-COUNT, an
      *> unedited numeric item (PIC 9), whose device form the 2002 text
      *> leaves to the implementor; it must go through a numeric-edited
      *> item; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PHYSFILE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DATA-FILE ASSIGN TO "PHYSDATA"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  DATA-FILE
           BLOCK CONTAINS 2 RECORDS.
       01  DATA-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-COUNT PIC 9 VALUE 0.
       01  WS-COUNT-ED PIC Z9.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT DATA-FILE
           MOVE "FIRST" TO DATA-REC
           WRITE DATA-REC
           MOVE "SECOND" TO DATA-REC
           WRITE DATA-REC
           MOVE "THIRD" TO DATA-REC
           WRITE DATA-REC
           CLOSE DATA-FILE
           OPEN INPUT DATA-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ DATA-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-COUNT
                       DISPLAY "[" DATA-REC "]"
               END-READ
           END-PERFORM
           CLOSE DATA-FILE
           MOVE WS-COUNT TO WS-COUNT-ED
           DISPLAY "COUNT" WS-COUNT-ED
           STOP RUN.
