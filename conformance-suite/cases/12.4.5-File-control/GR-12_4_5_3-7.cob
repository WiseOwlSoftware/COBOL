      *>--- conformance-case
      *> id: GR-12_4_5_3-7
      *> rules: [GR-12.4.5.3-7, GR-14.9.30.1-p1, 2014-GR-12.4.4.3-7, FMT-12.4.5.1,
      *>    2014-GR-14.9.29-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.3 GR7 (File control entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RELF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           MOVE 3 TO WS-KEY
           MOVE "THIRD" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "WRITE 3 FAILED"
           END-WRITE
           MOVE 1 TO WS-KEY
           MOVE "FIRST" TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "WRITE 1 FAILED"
           END-WRITE
           CLOSE RFILE
           OPEN INPUT RFILE
           MOVE 1 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "NO REC 1"
               NOT INVALID KEY DISPLAY RREC
           END-READ
           MOVE 3 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "NO REC 3"
               NOT INVALID KEY DISPLAY RREC
           END-READ
           MOVE 2 TO WS-KEY
           READ RFILE
               INVALID KEY DISPLAY "NO REC 2"
               NOT INVALID KEY DISPLAY RREC
           END-READ
           CLOSE RFILE
           STOP RUN.
