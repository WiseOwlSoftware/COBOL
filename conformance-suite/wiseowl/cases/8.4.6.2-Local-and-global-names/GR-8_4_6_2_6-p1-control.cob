      *>--- conformance-case
      *> id: GR-8_4_6_2_6-p1-control
      *> rules: [GR-8.4.6.2.6-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.6. Control of GR-8_4_6_2_6-p1: the file is GLOBAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L6O.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "r.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F IS GLOBAL LINAGE IS 5 LINES.
       01 FR PIC X.
       PROCEDURE DIVISION.
       M.
           CONTINUE.
           CALL "L6M".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L6M.
       PROCEDURE DIVISION.
       M.
           CONTINUE.
           CALL "L6D".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L6D.

       PROCEDURE DIVISION.
       M.
           DISPLAY LINAGE-COUNTER.
           EXIT PROGRAM.
       END PROGRAM L6D.
       END PROGRAM L6M.
       END PROGRAM L6O.
