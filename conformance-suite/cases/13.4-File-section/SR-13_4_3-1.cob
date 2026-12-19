      *>--- conformance-case
      *> id: SR-13_4_3-1
      *> rules: [SR-13.4.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.4.3 SR1 (File section). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "FSECTTMP"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT TFILE
           MOVE "HELLO" TO TREC
           WRITE TREC
           MOVE "WORLD" TO TREC
           WRITE TREC
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE
               AT END MOVE "Y" TO WS-EOF
           END-READ
           DISPLAY TREC
           READ TFILE
               AT END MOVE "Y" TO WS-EOF
           END-READ
           DISPLAY TREC
           READ TFILE
               AT END MOVE "Y" TO WS-EOF
           END-READ
           DISPLAY WS-EOF
           CLOSE TFILE
           STOP RUN.
