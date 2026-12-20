      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-18
      *> rules: [2002-GR-14.8.29.3-18]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR18 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDPOS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RDPOS.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-STAT PIC XX.
       01  WS-KEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
           OPEN OUTPUT RFILE
           MOVE 2 TO WS-KEY
           MOVE "BBBB" TO RREC
           WRITE RREC
           MOVE 5 TO WS-KEY
           MOVE "EEEE" TO RREC
           WRITE RREC
           CLOSE RFILE
           OPEN INPUT RFILE
           READ RFILE NEXT
               AT END DISPLAY "EOF1 " WS-STAT
               NOT AT END
               MOVE WS-KEY TO WS-KEY-E
               DISPLAY WS-KEY-E " " RREC
           END-READ
           READ RFILE NEXT
               AT END DISPLAY "EOF2 " WS-STAT
               NOT AT END
               MOVE WS-KEY TO WS-KEY-E
               DISPLAY WS-KEY-E " " RREC
           END-READ
           READ RFILE NEXT
               AT END DISPLAY "EOF3 " WS-STAT
               NOT AT END
               MOVE WS-KEY TO WS-KEY-E
               DISPLAY WS-KEY-E " " RREC
           END-READ
           CLOSE RFILE
           STOP RUN.
