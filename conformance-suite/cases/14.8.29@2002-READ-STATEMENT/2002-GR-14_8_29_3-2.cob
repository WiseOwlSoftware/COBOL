      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-2
      *> rules: [2002-GR-14.8.29.3-2, 2014-GR-14.9.29.3-2,
      *>    2014-GR-14.9.29.3-9]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.3 GR2 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDSTAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RDSTAT.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "ABCD" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           MOVE "99" TO WS-STAT
           READ F1
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY WS-STAT
           DISPLAY F1-REC
           MOVE "99" TO WS-STAT
           READ F1
               AT END CONTINUE
           END-READ
           DISPLAY WS-STAT
           CLOSE F1
           STOP RUN.
