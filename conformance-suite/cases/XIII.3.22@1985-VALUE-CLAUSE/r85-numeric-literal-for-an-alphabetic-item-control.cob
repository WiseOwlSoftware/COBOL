      *>--- conformance-case
      *> id: r85-numeric-literal-for-an-alphabetic-item-control
      *> rules: [1985-GR-XIII.3.22.4-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of r85-numeric-literal-for-an-alphabetic-item: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H14C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC AA VALUE "AB".
           02  COLUMN 4 PIC XBX VALUE "1 2".
           02  COLUMN 8 PIC ZZ9 VALUE "  7".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
