      *>--- conformance-case
      *> id: 2002-SR-14_8_33_2-4
      *> rules: [2002-SR-14.8.33.2-4]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-19]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.2 SR4 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "REWFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 IS GLOBAL.
       01  F1-REC PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "AAAAA" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN I-O F1
           READ F1
           CALL "INNER"
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY F1-REC
           CLOSE F1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           MOVE "BBBBB" TO F1-REC
           REWRITE F1-REC
           DISPLAY "REWRITTEN"
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
