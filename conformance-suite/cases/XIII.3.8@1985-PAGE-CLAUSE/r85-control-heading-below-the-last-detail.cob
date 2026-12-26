      *>--- conformance-case
      *> id: r85-control-heading-below-the-last-detail
      *> rules: [1985-SR-XIII.3.8.3-8, 1985-GR-XIII.3.10.8-2,
      *>    1985-GR-XIII.3.8.4-1]
      *> flag: {kind: syntax, at: [85], why: "the LINE NUMBER clause
      *>    and the PAGE clause are in the source"}
      *> control: r85-control-heading-below-the-last-detail-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.8.3 SR8 c: a control heading is in the part of the
      *> page "that extends from the line number specified by integer-3
      *> to the line number specified by integer-4, inclusive". LAST
      *> DETAIL is 12 and the control heading is on line 13.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H04.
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
       01  CH-1 TYPE CH KA.
<<         02  LINE 13 COLUMN 1 PIC X VALUE "C".
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
