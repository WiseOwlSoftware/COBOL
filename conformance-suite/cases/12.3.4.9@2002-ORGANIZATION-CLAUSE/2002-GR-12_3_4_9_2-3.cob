      *>--- conformance-case
      *> id: 2002-GR-12_3_4_9_2-3
      *> rules: [2002-GR-12.3.4.9.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.9.2 GR3 (ORGANIZATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR3:
      *> each record is uniquely identified by an integer value greater
      *> than zero that specifies the record's logical ordinal position;
      *> the test DISPLAYs unedited numeric WS-KEY; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELORG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RELFILE"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-KX PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           MOVE 3 TO WS-KEY
           MOVE "THIRD" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "BAD WRITE 3"
           END-WRITE
           MOVE 1 TO WS-KEY
           MOVE "FIRST" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "BAD WRITE 1"
           END-WRITE
           CLOSE RFILE
           OPEN INPUT RFILE
           READ RFILE NEXT RECORD
               AT END DISPLAY "END"
               NOT AT END
                   MOVE WS-KEY TO WS-KX
                   DISPLAY WS-KX " " RREC(1:5)
           END-READ
           READ RFILE NEXT RECORD
               AT END DISPLAY "END"
               NOT AT END
                   MOVE WS-KEY TO WS-KX
                   DISPLAY WS-KX " " RREC(1:5)
           END-READ
           READ RFILE NEXT RECORD
               AT END DISPLAY "END"
               NOT AT END
                   MOVE WS-KEY TO WS-KX
                   DISPLAY WS-KX " " RREC(1:5)
           END-READ
           MOVE 3 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "BAD 3"
               NOT INVALID KEY DISPLAY "RANDOM " RREC(1:5)
           END-READ
           MOVE 2 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "NO 2"
               NOT INVALID KEY DISPLAY "FOUND 2"
           END-READ
           CLOSE RFILE
           STOP RUN.
