      *>--- conformance-case
      *> id: 2002-GR-13_16_13_3-1
      *> rules: [2002-GR-13.16.13.3-1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.13.3 GR1 (CODE-SET clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC-ALPHA IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CS-FILE ASSIGN TO "CSFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  CS-FILE
           CODE-SET IS ASC-ALPHA.
       01  CS-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-SAVE PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT CS-FILE
           MOVE "HELLO 2002" TO CS-REC
           WRITE CS-REC
           CLOSE CS-FILE
           OPEN INPUT CS-FILE
           READ CS-FILE
               AT END DISPLAY "EOF"
           END-READ
           MOVE CS-REC TO WS-SAVE
           CLOSE CS-FILE
           DISPLAY WS-SAVE
           IF WS-SAVE = "HELLO 2002"
               DISPLAY "ROUND TRIP OK"
           ELSE
               DISPLAY "ROUND TRIP BAD"
           END-IF
           STOP RUN.
