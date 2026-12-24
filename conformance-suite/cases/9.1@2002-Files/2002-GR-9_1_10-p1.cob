      *>--- conformance-case
      *> id: 2002-GR-9_1_10-p1
      *> rules: [2002-GR-9.1.10-p1]
      *> accept: [2002]
      *> requires: [2002-B.3-18]
      *> source-format: fixed
      *>---
      *> §2002:9.1.10 p1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VOLPTR2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "VOLPTR2.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "FIRST1" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN EXTEND SEQ-FILE
           MOVE "SECND2" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ SEQ-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "READ " SEQ-REC
               END-READ
           END-PERFORM
           DISPLAY "END " WS-STAT
           CLOSE SEQ-FILE
           STOP RUN.
