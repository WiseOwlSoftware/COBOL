      *>--- conformance-case
      *> id: next_group_absolute_after_a_group_of_two_lines
      *> rules: [SR-13.18.37.3-6, 2014-SR-13.18.37.2-6,
      *>    2002-SR-13.16.35.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> next-group-absolute-at-the-last-of-two-lines-heading and
      *> next-group-absolute-at-the-last-of-two-lines-footing:
      *> §2023:13.18.37.3 SR6 with integer-1 one greater than the last
      *> line number of each group, 4 after line 3 and 25 after line
      *> 24.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGA2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "nga2.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES FIRST DETAIL 5 FOOTING 20.
       01  H TYPE RH NEXT GROUP 4.
           02  LINE 2 COLUMN 1 PIC X VALUE "H".
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "I".
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       01  F TYPE PF NEXT GROUP 25.
           02  LINE 22 COLUMN 1 PIC X VALUE "F".
           02  LINE PLUS 2 COLUMN 1 PIC X VALUE "G".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
