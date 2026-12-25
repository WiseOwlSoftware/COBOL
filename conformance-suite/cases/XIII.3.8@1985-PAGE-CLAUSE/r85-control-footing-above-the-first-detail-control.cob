      *>--- conformance-case
      *> id: r85-control-footing-above-the-first-detail-control
      *> rules: [1985-SR-XIII.3.8.3-8]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of r85-control-footing-above-the-first-detail: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H05C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  KA PIC X VALUE "1".
       REPORT SECTION.
       RD  R1 CONTROL IS KA PAGE LIMIT 20 LINES HEADING 2
               FIRST DETAIL 5 LAST DETAIL 12 FOOTING 15.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  CF-1 TYPE CF KA.
           02  LINE 5 COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
