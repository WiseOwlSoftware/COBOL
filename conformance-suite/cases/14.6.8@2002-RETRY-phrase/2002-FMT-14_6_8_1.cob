      *>--- conformance-case
      *> id: 2002-FMT-14_6_8_1
      *> rules: [2002-FMT-14.6.8.1, 2014-FMT-14.7.8.1,
      *>    2002-FMT-14.8.47.1, FMT-14.7.9.2]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:14.6.8.1 (RETRY phrase). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETRYT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RETRYF.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC XX.
       01 N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "ALPHA" TO F-REC
           WRITE F-REC RETRY N + 1 TIMES
           DISPLAY WS-FS
           MOVE "BETA" TO F-REC
           WRITE F-REC RETRY FOREVER
           DISPLAY WS-FS
           CLOSE F
           OPEN INPUT F
           READ F RETRY FOR N - 1 SECONDS
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY F-REC(1:5)
           END-READ
           READ F RETRY 1 TIMES
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY F-REC(1:4)
           END-READ
           READ F RETRY 1 SECONDS
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY F-REC
           END-READ
           CLOSE F
           STOP RUN.
