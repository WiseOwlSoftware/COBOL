      *>--- conformance-case
      *> id: 2002-SR-12_3_4_10_2-1-control
      *> rules: [2002-SR-12.3.4.10.2-1]
      *> accept: [2002]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-12_3_4_10_2-1:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTESTK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "PADOUT"
               ORGANIZATION IS SEQUENTIAL
<<             PADDING CHARACTER IS "A".
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
