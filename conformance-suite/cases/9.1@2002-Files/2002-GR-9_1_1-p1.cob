      *>--- conformance-case
      *> id: 2002-GR-9_1_1-p1
      *> rules: [2002-GR-9.1.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.1 p1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Portability
      *> rule: never DISPLAY an unedited numeric item. DISPLAY "COUNT="
      *> WS-CNT shows PIC 9 WS-CNT directly; its displayed form is the
      *> implementor's (14.9.11.4 GR1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FILEPHYS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DATA-FILE ASSIGN TO "FILEPHYS.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  DATA-FILE
           BLOCK CONTAINS 2 RECORDS.
       01  DATA-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-CNT PIC 9 VALUE 0.
       01  WS-CNT-E PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT DATA-FILE
           MOVE "ALPHA" TO DATA-REC
           WRITE DATA-REC
           MOVE "BETA" TO DATA-REC
           WRITE DATA-REC
           MOVE "GAMMA" TO DATA-REC
           WRITE DATA-REC
           CLOSE DATA-FILE
           OPEN INPUT DATA-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ DATA-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-CNT
                       DISPLAY "REC=" DATA-REC "|"
               END-READ
           END-PERFORM
           CLOSE DATA-FILE
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "COUNT=" WS-CNT-E
           STOP RUN.
