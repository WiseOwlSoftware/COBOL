      *>--- conformance-case
      *> id: 2002-GR-9_1_7_3-p3
      *> rules: [2002-GR-9.1.7.3-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.7.3 p3 (Organization). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Records 002 and 003 share alternate key B, legal by "the value
      *> of a particular alternate record key need not be unique"; but
      *> DISPLAY WS-CNT shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTDUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ALTDUPF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-ID
               ALTERNATE RECORD KEY IS REC-ALT WITH DUPLICATES
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05 REC-ID  PIC X(3).
           05 REC-ALT PIC X.
       WORKING-STORAGE SECTION.
       01  WS-FS  PIC XX.
       01  WS-OK  PIC X VALUE "Y".
       01  WS-CNT PIC 9 VALUE 0.
       01  WS-CNT-ED PIC Z9.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "001" TO REC-ID
           MOVE "A" TO REC-ALT
           PERFORM WRITE-PARA
           MOVE "002" TO REC-ID
           MOVE "B" TO REC-ALT
           PERFORM WRITE-PARA
           MOVE "003" TO REC-ID
           MOVE "B" TO REC-ALT
           PERFORM WRITE-PARA
           MOVE "004" TO REC-ID
           MOVE "C" TO REC-ALT
           PERFORM WRITE-PARA
           CLOSE F
           IF WS-OK = "Y"
               DISPLAY "WRITES OK"
           ELSE
               DISPLAY "WRITE FAILED"
           END-IF
           OPEN INPUT F
           MOVE "B" TO REC-ALT
           START F KEY IS EQUAL TO REC-ALT
               INVALID KEY MOVE "Y" TO WS-EOF
           END-START
           PERFORM UNTIL WS-EOF = "Y"
               READ F NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF REC-ALT = "B"
                           ADD 1 TO WS-CNT
                       ELSE
                           MOVE "Y" TO WS-EOF
                       END-IF
               END-READ
           END-PERFORM
           CLOSE F
           MOVE WS-CNT TO WS-CNT-ED
           DISPLAY "COUNT " WS-CNT-ED
           STOP RUN.
       WRITE-PARA.
           WRITE F-REC
               INVALID KEY MOVE "N" TO WS-OK
           END-WRITE
           IF WS-FS(1:1) NOT = "0"
               MOVE "N" TO WS-OK
           END-IF.
