      *>--- conformance-case
      *> id: r85-next-group-1000
      *> rules: [1985-SR-XIII.3.16.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-next-group-1000-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.16.3 SR2: "Integer-1 and integer-2 must not exceed
      *> three significant digits in length." Integer-1, the line of the
      *> absolute NEXT GROUP clause, is 1000. (No page has a line 1000 at
      *> COBOL-85: the page limit has three digits too, so the entry
      *> breaks that limit as well.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H11.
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
<<         NEXT GROUP 1000.
           02  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
