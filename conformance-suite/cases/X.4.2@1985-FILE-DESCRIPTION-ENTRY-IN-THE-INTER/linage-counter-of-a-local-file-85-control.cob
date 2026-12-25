      *>--- conformance-case
      *> id: linage-counter-of-a-local-file-85-control
      *> rules: [1985-GR-X.4.2.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of linage-counter-of-a-local-file-85: the entry of
      *> F has the GLOBAL clause (§1985:X.4.2.4 GR1). OPEN OUTPUT sets
      *> the register to one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609LCP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M609LCP.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F IS GLOBAL LINAGE IS 10 LINES.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           CALL "M609LCQ".
           CLOSE F.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609LCQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE LINAGE-COUNTER TO N.
           DISPLAY "COUNTER " N.
           EXIT PROGRAM.
       END PROGRAM M609LCQ.
       END PROGRAM M609LCP.
