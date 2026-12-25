      *>--- conformance-case
      *> id: SR-13_18_27_3-3
      *> rules: [SR-13.18.27.3-3, 2014-FMT-13.4.4.1,
      *>    2014-GR-13.18.27.3-1, 2014-GR-13.18.27.3-2,
      *>    2014-SR-13.18.27.2-1, SR-13.18.27.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR3 (GLOBAL clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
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
       01  GREC PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT GFILE
           MOVE "HELLO" TO GREC
           WRITE GREC
           CLOSE GFILE
           CALL "INNER"
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           OPEN INPUT GFILE
           READ GFILE
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY GREC
           END-READ
           CLOSE GFILE
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM OUTER.
