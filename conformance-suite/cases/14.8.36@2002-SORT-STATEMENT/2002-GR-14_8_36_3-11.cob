      *>--- conformance-case
      *> id: 2002-GR-14_8_36_3-11
      *> rules: [2002-GR-14.8.36.3-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.3 GR11 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> GR11: all the records in the file(s) referenced by file-name-2
      *> are transferred to file-name-1; the test DISPLAYs unedited
      *> numeric WS-COUNT and group SRT-REC holding numeric SRT-KEY; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTUSE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO "SRTIN.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SRT-FILE ASSIGN TO "SRTWK.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD IN-FILE.
       01 IN-REC PIC X(5).
       SD SRT-FILE.
       01 SRT-REC.
          05 SRT-KEY PIC 9(3).
          05 SRT-DATA PIC X(2).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       01 WS-COUNT PIC 9 VALUE 0.
       01 WS-COUNT-ED PIC 9.
       01  WS-COUNT-ED-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN-FILE
           MOVE "300CC" TO IN-REC
           WRITE IN-REC
           MOVE "100AA" TO IN-REC
           WRITE IN-REC
           MOVE "200BB" TO IN-REC
           WRITE IN-REC
           CLOSE IN-FILE
           SORT SRT-FILE ON ASCENDING KEY SRT-KEY
               USING IN-FILE
               OUTPUT PROCEDURE IS OUT-PROC
           MOVE WS-COUNT TO WS-COUNT-ED
           MOVE WS-COUNT-ED TO WS-COUNT-ED-E
           DISPLAY "COUNT " WS-COUNT-ED-E
           OPEN INPUT IN-FILE
           READ IN-FILE
               AT END DISPLAY "EMPTY"
               NOT AT END DISPLAY "FIRST " IN-REC
           END-READ
           CLOSE IN-FILE
           STOP RUN.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SRT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-COUNT
                       DISPLAY SRT-DATA
               END-RETURN
           END-PERFORM.
