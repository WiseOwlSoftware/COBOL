      *>--- conformance-case
      *> id: 1985-SR-IV_4_3_8_1-L2_8-control
      *> rules: [1985-SR-IV.4.3.8.1-L2.8, 1985-SR-IV.4.3.8.1-3,
      *>    1985-GR-VII.3.7.4-9]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_3_8_1-L2_8: the same program with
      *> the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCQUAL-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE1 ASSIGN TO "lcqa85.txt".
           SELECT PFILE2 ASSIGN TO "lcqb85.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE1 LINAGE IS 20 LINES.
       01  P1-REC PIC X(20).
       FD  PFILE2 LINAGE IS 30 LINES.
       01  P2-REC PIC X(20).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PFILE1 PFILE2.
           IF LINAGE-COUNTER OF PFILE1 = 1 DISPLAY "ONE".
           CLOSE PFILE1 PFILE2.
           STOP RUN.
