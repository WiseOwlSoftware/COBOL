      *>--- conformance-case
      *> id: g2002-padding-literal-numeric-control
      *> rules: [2002-SR-12.3.4.10.2-1]
      *> accept: [2002]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of g2002-padding-literal-numeric:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTESTEK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "PADOUT"
               ORGANIZATION IS SEQUENTIAL
<<             PADDING CHARACTER IS "5".
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
