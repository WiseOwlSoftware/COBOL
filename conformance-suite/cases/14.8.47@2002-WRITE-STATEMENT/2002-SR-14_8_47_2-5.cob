      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-5
      *> rules: [2002-SR-14.8.47.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR5 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Suite rule: never DISPLAY an unedited numeric item. WS-COUNT
      *> PIC 9 is DISPLAYed directly in two places; 14.9.11.4 GR1 leaves
      *> its device form to the implementor; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRT01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "WRT01.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC.
           05 OUT-TEXT PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-EOF   PIC X VALUE "N".
       01  WS-COUNT PIC 9 VALUE 0.
       01  WS-CNT-ED PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           MOVE "ALPHA" TO OUT-TEXT
           WRITE OUT-REC OF OUT-FILE
           MOVE "BETA" TO OUT-TEXT OF OUT-REC OF OUT-FILE
           WRITE OUT-REC IN OUT-FILE
           MOVE "GAMMA" TO OUT-TEXT
           WRITE OUT-REC
           CLOSE OUT-FILE
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-COUNT
                       MOVE WS-COUNT TO WS-CNT-ED
                       DISPLAY "REC " WS-CNT-ED " " OUT-TEXT(1:5)
               END-READ
           END-PERFORM
           CLOSE OUT-FILE
           MOVE WS-COUNT TO WS-CNT-ED
           DISPLAY "COUNT " WS-CNT-ED
           STOP RUN.
