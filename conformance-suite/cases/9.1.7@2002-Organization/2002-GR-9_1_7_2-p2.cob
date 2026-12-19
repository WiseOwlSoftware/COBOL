      *>--- conformance-case
      *> id: 2002-GR-9_1_7_2-p2
      *> rules: [2002-GR-9.1.7.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.7.2 p2 (Organization). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: Each
      *> logical record in a relative file is identified by the relative
      *> record number of its storage area; the tenth record is in the
      *> tenth record area whatever is in areas 1-9; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELORG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RELORG.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-KEY-E PIC ZZZ9.
       01  WS-FS  PIC XX.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT RFILE
           MOVE 10 TO WS-KEY
           MOVE "TENTH" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "WRITE 10 FAILED"
           END-WRITE
           MOVE 3 TO WS-KEY
           MOVE "THIRD" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "WRITE 3 FAILED"
           END-WRITE
           CLOSE RFILE
           OPEN INPUT RFILE
           MOVE 10 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "READ 10: INVALID KEY"
               NOT INVALID KEY DISPLAY "READ 10: " RREC
           END-READ
           MOVE 5 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "READ 5: INVALID KEY"
               NOT INVALID KEY DISPLAY "READ 5: " RREC
           END-READ
           MOVE 1 TO WS-KEY
           START RFILE KEY IS NOT LESS THAN WS-KEY
               INVALID KEY DISPLAY "START FAILED"
           END-START
           PERFORM UNTIL WS-EOF = "Y"
               READ RFILE NEXT RECORD
                   AT END
                       MOVE "Y" TO WS-EOF
                       DISPLAY "END OF FILE"
                   NOT AT END
                       MOVE WS-KEY TO WS-KEY-E
                       DISPLAY "NEXT " WS-KEY-E " " RREC
               END-READ
           END-PERFORM
           CLOSE RFILE
           STOP RUN.
