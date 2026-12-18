      *>--- conformance-case
      *> id: 2002-GR-14_8_43_3-1
      *> rules: [2002-GR-14.8.43.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.43.3 GR1 (UNLOCK statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNLKTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "UNLKTEST"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "RECORD-ONE" TO TREC
           WRITE TREC
           CLOSE TFILE
           OPEN I-O TFILE
           READ TFILE
           DISPLAY TREC
           UNLOCK TFILE
           DISPLAY "FIRST UNLOCK " FS(1:1)
           UNLOCK TFILE
           DISPLAY "SECOND UNLOCK " FS(1:1)
           CLOSE TFILE
           DISPLAY "DONE"
           STOP RUN.
