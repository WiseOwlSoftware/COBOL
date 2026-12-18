      *>--- conformance-case
      *> id: 2002-GR-12_3-p1
      *> rules: [2002-GR-12.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3 p1 (Environment division). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOSEC2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "IOSECT2"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "DELTA" TO TREC
           WRITE TREC
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE INTO WS-REC
               AT END MOVE "EMPTY" TO WS-REC
           END-READ
           CLOSE TFILE
           DISPLAY "READ " WS-REC
           STOP RUN.
