      *>--- conformance-case
      *> id: r85-next-group-1000-control
      *> rules: [1985-SR-XIII.3.16.3-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of r85-next-group-1000: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H11C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 999 LINES HEADING 1 FIRST DETAIL 1
               LAST DETAIL 999 FOOTING 999.
       01  DE-1 TYPE DE LINE PLUS 1
           NEXT GROUP 999.
           02  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
