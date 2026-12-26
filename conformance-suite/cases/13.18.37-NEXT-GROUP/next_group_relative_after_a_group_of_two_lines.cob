      *>--- conformance-case
      *> id: next_group_relative_after_a_group_of_two_lines
      *> rules: [SR-13.18.37.3-7, 2014-SR-13.18.37.2-7,
      *>    2002-SR-13.16.35.2-7, SR-13.18.37.3-6,
      *>    2014-SR-13.18.37.2-6, 2002-SR-13.16.35.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> next-group-relative-after-the-last-of-two-lines-heading and
      *> next-group-relative-after-the-last-of-two-lines-footing:
      *> §2023:13.18.37.3 SR7 at its limits. 3 plus 1 is less than the
      *> FIRST DETAIL integer 5, and 25 plus 5 is the page limit 30.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGR2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ngr2.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES FIRST DETAIL 5 FOOTING 20.
       01  H TYPE RH NEXT GROUP PLUS 1.
           02  LINE 2 COLUMN 1 PIC X VALUE "H".
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "I".
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       01  F TYPE PF NEXT GROUP PLUS 5.
           02  LINE 22 COLUMN 1 PIC X VALUE "F".
           02  LINE PLUS 3 COLUMN 1 PIC X VALUE "G".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
