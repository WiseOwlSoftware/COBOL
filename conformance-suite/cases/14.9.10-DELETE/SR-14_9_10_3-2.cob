      *>--- conformance-case
      *> id: SR-14_9_10_3-2
      *> rules: [SR-14.9.10.3-2]
      *> accept: {from: 2023}
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.10.3 SR2 (DELETE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELSEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "DELSEQRF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT RFILE
           MOVE "AAA" TO RREC
           WRITE RREC
           MOVE "BBB" TO RREC
           WRITE RREC
           MOVE "CCC" TO RREC
           WRITE RREC
           CLOSE RFILE
           OPEN I-O RFILE
           READ RFILE
           DISPLAY "READ " RREC
           DELETE RFILE RECORD
           DISPLAY "DELETE " WS-FS
           CLOSE RFILE
           OPEN INPUT RFILE
           PERFORM UNTIL WS-EOF = "Y"
               READ RFILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY "LEFT " RREC
               END-READ
           END-PERFORM
           CLOSE RFILE
           STOP RUN.
