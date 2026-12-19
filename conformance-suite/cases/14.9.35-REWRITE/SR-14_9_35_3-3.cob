      *>--- conformance-case
      *> id: SR-14_9_35_3-3
      *> rules: [SR-14.9.35.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.35.3 SR3 (REWRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "RWGLOB.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE IS GLOBAL.
       01  TREC PIC X(9).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX IS GLOBAL.
       PROCEDURE DIVISION.
           OPEN OUTPUT TFILE
           MOVE "ORIGINAL" TO TREC
           WRITE TREC
           CLOSE TFILE
           OPEN I-O TFILE
           READ TFILE
           CALL "INNERP"
           DISPLAY WS-FS
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE
           DISPLAY TREC
           CLOSE TFILE
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           MOVE "REWRITTEN" TO TREC
           REWRITE TREC
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
