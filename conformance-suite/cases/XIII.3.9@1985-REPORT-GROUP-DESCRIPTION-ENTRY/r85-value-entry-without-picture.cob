      *>--- conformance-case
      *> id: r85-value-entry-without-picture
      *> rules: [1985-SR-XIII.3.9.3-11]
      *> flag: {kind: syntax, at: [85]}
      *> control: c13d-rgd-source-without-picture-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR11: "Table 1 below shows all permissible
      *> clause combinations for a format 3 entry." The PIC column is M,
      *> mandatory, in every row, the VALUE row included. The entry has
      *> COLUMN and VALUE and no PICTURE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H06.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DE-1 TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 SOURCE N.
<<             03  COLUMN 3 VALUE "B".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
