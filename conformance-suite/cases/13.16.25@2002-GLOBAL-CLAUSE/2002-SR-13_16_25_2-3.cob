      *>--- conformance-case
      *> id: 2002-SR-13_16_25_2-3
      *> rules: [2002-SR-13.16.25.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.25.2 SR3 (GLOBAL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GFILE ASSIGN TO "GFILE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  GFILE GLOBAL.
       01  GREC PIC X(7).
       PROCEDURE DIVISION.
           OPEN OUTPUT GFILE
           CALL "INNER"
           CLOSE GFILE
           OPEN INPUT GFILE
           READ GFILE
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY GREC
           END-READ
           CLOSE GFILE
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           MOVE "WRITTEN" TO GREC
           WRITE GREC
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
