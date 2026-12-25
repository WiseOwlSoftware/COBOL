      *>--- conformance-case
      *> id: g2002-padding-item-numeric-control
      *> rules: [2002-SR-12.3.4.10.2-3, 1985-SR-VII.2.7.3-3]
      *> accept: [85, 2002]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of g2002-padding-item-numeric:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTESTBK.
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
       01  PAD-CHAR PIC 9 VALUE 1.
       01  PAD-ONE PIC X VALUE "*".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
