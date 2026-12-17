      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-12
      *> rules: [2002-GR-14.8.29.3-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR12 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RDTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC XX.
       01 WS-REC PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "ABCDE" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           MOVE SPACES TO WS-REC
           READ F1 INTO WS-REC
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY "NOT AT END " WS-REC
           END-READ
           DISPLAY "STATUS " WS-STAT
           READ F1
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY "BAD"
           END-READ
           CLOSE F1
           STOP RUN.
