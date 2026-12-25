      *>--- conformance-case
      *> id: pb5166-linage-counter-visible-files-2014-control
      *> rules: [SR-8.4.2.2.3-8, 2014-SR-8.4.1.1.2-8]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of pb5166-linage-counter-visible-files-2014: the
      *> reference is qualified. OPEN OUTPUT sets the counter to one
      *> (§2014:13.18.34.3 GR7d).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5166F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE1 ASSIGN TO "PB5166F1.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE1 IS GLOBAL LINAGE IS 20 LINES.
       01  P1-REC PIC X(20).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB5166G".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5166G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE2 ASSIGN TO "PB5166F2.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE2 LINAGE IS 30 LINES.
       01  P2-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  E PIC Z9.
       PROCEDURE DIVISION.
       IN-PARA.
           OPEN OUTPUT PFILE2.
           MOVE LINAGE-COUNTER OF PFILE2 TO E.
           DISPLAY E.
           CLOSE PFILE2.
           EXIT PROGRAM.
       END PROGRAM PB5166G.
       END PROGRAM PB5166F.
