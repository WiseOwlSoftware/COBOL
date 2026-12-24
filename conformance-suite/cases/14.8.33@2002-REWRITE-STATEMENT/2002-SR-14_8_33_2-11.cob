      *>--- conformance-case
      *> id: 2002-SR-14_8_33_2-11
      *> rules: [2002-SR-14.8.33.2-11]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-19]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.2 SR11 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REWR01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DFILE ASSIGN TO "REWR01.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  DFILE.
       01  DREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       01  WS-NEW PIC X(5) VALUE "GAMMA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT DFILE
           MOVE "ALPHA" TO DREC
           WRITE DREC
           MOVE "DELTA" TO DREC
           WRITE DREC
           CLOSE DFILE
           OPEN I-O DFILE
           READ DFILE
           REWRITE FILE DFILE FROM WS-NEW
           DISPLAY "RW " WS-FS
           CLOSE DFILE
           OPEN INPUT DFILE
           READ DFILE
           DISPLAY DREC
           READ DFILE
           DISPLAY DREC
           CLOSE DFILE
           STOP RUN.
