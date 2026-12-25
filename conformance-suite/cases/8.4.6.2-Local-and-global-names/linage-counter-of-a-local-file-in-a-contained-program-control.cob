      *>--- conformance-case
      *> id: linage-counter-of-a-local-file-in-a-contained-program-control
      *> rules: [GR-8.4.6.2.6-p1, 2014-GR-8.4.5.1.5-p1,
      *>    2002-GR-8.4.5.1.5-p1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> linage-counter-of-a-local-file-in-a-contained-program: the
      *> file description entry has the GLOBAL clause. OPEN OUTPUT sets
      *> the counter to one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCLOCC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "LCLOCC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F IS GLOBAL LINAGE IS 10 LINES.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           CALL "LCINC".
           CLOSE F.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCINC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE LINAGE-COUNTER TO N.
           DISPLAY "COUNTER " N.
           EXIT PROGRAM.
       END PROGRAM LCINC.
       END PROGRAM LCLOCC.
