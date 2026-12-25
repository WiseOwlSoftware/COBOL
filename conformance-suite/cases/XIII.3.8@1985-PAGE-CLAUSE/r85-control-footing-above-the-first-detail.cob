      *>--- conformance-case
      *> id: r85-control-footing-above-the-first-detail
      *> rules: [1985-SR-XIII.3.8.3-8, 1985-GR-XIII.3.10.8-1]
      *> flag: {kind: syntax, at: [85], why: "the line number of
      *>    the control footing and the FIRST DETAIL phrase are in the
      *>    source"}
      *> control: r85-control-footing-above-the-first-detail-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.8.3 SR8 d: a control footing is in the part of the
      *> page "that extends from the line number specified by integer-3
      *> to the line number specified by integer-5, inclusive". FIRST
      *> DETAIL is 5 and the control footing is on line 4.
      *> §1985:XIII.3.10.8 GR1: "The first line number on which a body
      *> group can be presented is the line number specified by the
      *> FIRST DETAIL phrase of the PAGE clause."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H05.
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
<<         02  LINE 4 COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
