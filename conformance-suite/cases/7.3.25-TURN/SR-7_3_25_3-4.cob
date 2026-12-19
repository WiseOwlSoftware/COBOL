      *>--- conformance-case
      *> id: SR-7_3_25_3-4
      *> rules: [SR-7.3.25.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.25.3 SR4 (TURN directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "TURNIO.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       >>TURN EC-I-O TFILE CHECKING ON
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "HELLO" TO TREC
           WRITE TREC
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE
               AT END DISPLAY "EARLY END"
               NOT AT END DISPLAY "READ " TREC(1:5)
           END-READ
           READ TFILE
               AT END DISPLAY "AT END " WS-FS
               NOT AT END DISPLAY "EXTRA RECORD"
           END-READ
           CLOSE TFILE
           STOP RUN.
