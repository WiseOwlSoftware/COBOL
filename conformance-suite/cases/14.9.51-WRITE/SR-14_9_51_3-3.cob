      *>--- conformance-case
      *> id: SR-14_9_51_3-3
      *> rules: [SR-14.9.51.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.51.3 SR3 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELWR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RELWRDAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-FS PIC XX.
       01  WS-KEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           MOVE "ALPHA" TO RREC
           WRITE RREC
           DISPLAY WS-FS
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY WS-KEY-E
           MOVE "BRAVO" TO RREC
           WRITE RREC
           DISPLAY WS-FS
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY WS-KEY-E
           CLOSE RFILE
           OPEN INPUT RFILE
           READ RFILE
           DISPLAY RREC
           READ RFILE
           DISPLAY RREC
           CLOSE RFILE
           STOP RUN.
