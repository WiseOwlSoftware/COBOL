      *>--- conformance-case
      *> id: 2002-GR-9_1_7_1-p1
      *> rules: [2002-GR-9.1.7.1-p1, 2014-GR-9.1.7.1-p1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-18, 2014-A.3-28]
      *> source-format: fixed
      *>---
      *> §2002:9.1.7.1 p1 (Organization). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQORG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "SEQORG.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "BRAVO" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "ALPHA" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "CHARL" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN EXTEND SEQ-FILE
           MOVE "DELTA" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ SEQ-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY SEQ-REC
               END-READ
           END-PERFORM
           CLOSE SEQ-FILE
           STOP RUN.
