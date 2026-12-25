      *>--- conformance-case
      *> id: pb5924-rd-without-group-85-control
      *> rules: [1985-FMT-IV.6.3.2.2.1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of pb5924-rd-without-group-85: a report group
      *> description entry follows the report description entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOGRP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "nogrp85.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       REPORT SECTION.
       RD  R-1.
       01  D-1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "REPORT".
           STOP RUN.
