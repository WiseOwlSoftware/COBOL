      *>--- conformance-case
      *> id: 2002-GR-9_1_11-p1
      *> rules: [2002-GR-9.1.11-p1, 2014-GR-9.1.4-p1, 2014-GR-9.1.11-p2,
      *>    2014-GR-9.1.11-p1, 2002-GR-9.1.4-p1, 2002-GR-9.1.11-p2]
      *> accept: [2002, 2014]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2002:9.1.11 p1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPITEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "FPIFILE"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X.
       WORKING-STORAGE SECTION.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "A" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "B" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "C" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN I-O SEQ-FILE
           READ SEQ-FILE
           DISPLAY "READ1 " SEQ-REC
           MOVE "X" TO SEQ-REC
           REWRITE SEQ-REC
           READ SEQ-FILE
           DISPLAY "READ2 " SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           PERFORM UNTIL EOF-SW = "Y"
               READ SEQ-FILE
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY "FINAL " SEQ-REC
               END-READ
           END-PERFORM
           CLOSE SEQ-FILE
           STOP RUN.
