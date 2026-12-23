      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_9-p1
      *> rules: [2002-GR-8.3.1.1.1.9-p1, 2014-GR-8.3.1.1.1.9-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1.9 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WORK-FILE ASSIGN TO "FNTEST1"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  WORK-FILE.
       01  WORK-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT WORK-FILE
           MOVE "ALPHA" TO WORK-REC
           WRITE WORK-REC
           MOVE "GAMMA" TO WORK-REC
           WRITE WORK-REC
           CLOSE WORK-FILE
           OPEN INPUT WORK-FILE
           READ WORK-FILE INTO WS-REC
               AT END DISPLAY "PREMATURE EOF"
           END-READ
           DISPLAY WS-REC
           READ WORK-FILE INTO WS-REC
               AT END DISPLAY "PREMATURE EOF"
           END-READ
           DISPLAY WS-REC
           READ WORK-FILE INTO WS-REC
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY "EXTRA RECORD"
           END-READ
           CLOSE WORK-FILE
           STOP RUN.
