      *>--- conformance-case
      *> id: 2002-GR-13_16_13_3-5
      *> rules: [2002-GR-13.16.13.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.13.3 GR5 (CODE-SET clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSFMT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CS-FILE ASSIGN TO "CSFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  CS-FILE
           FORMAT IS CHARACTER DATA
           CODE-SET IS ASC.
       01  CS-REC.
           05 CS-A PIC X(5).
           05 CS-N PIC 9(3).
       WORKING-STORAGE SECTION.
       01  WS-SUM PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT CS-FILE
           MOVE "HELLO" TO CS-A
           MOVE 123 TO CS-N
           WRITE CS-REC
           CLOSE CS-FILE
           MOVE SPACES TO CS-REC
           OPEN INPUT CS-FILE
           READ CS-FILE
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY CS-A
           ADD 1 TO CS-N GIVING WS-SUM
           DISPLAY WS-SUM
           CLOSE CS-FILE
           STOP RUN.
