      *>--- conformance-case
      *> id: 2002-SR-12_3_4_10_2-3-control
      *> rules: [2002-SR-12.3.4.10.2-3, 1985-SR-VII.2.7.3-3]
      *> accept: [85, 2002]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-12_3_4_10_2-3:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTESTK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "PADOUT.DAT"
               ORGANIZATION IS SEQUENTIAL
<<             PADDING CHARACTER IS PAD-ONE.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  PAD-CHAR PIC XX VALUE "**".
       01  PAD-ONE PIC X VALUE "*".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
