      *>--- conformance-case
      *> id: next-group-absolute-at-the-last-of-two-lines-footing
      *> rules: [SR-13.18.37.3-6, 2014-SR-13.18.37.2-6,
      *>    2002-SR-13.16.35.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: next_group_absolute_after_a_group_of_two_lines
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.3 SR6 (§2014:13.18.37.2 SR6, §2002:13.16.35.2
      *> SR6): "c) If the current report group is a page footing,
      *> integer-1 shall be greater than the minimum last line number
      *> of the report group."
      *> The footing has the lines 22 and 24, so its last line number
      *> is 24 and integer-1 is not greater. A compiler that takes the
      *> first line, or the only absolute one, accepts 24.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGAF2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ngaf2.prt".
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
<<     01  F TYPE PF NEXT GROUP 24.
           02  LINE 22 COLUMN 1 PIC X VALUE "F".
           02  LINE PLUS 2 COLUMN 1 PIC X VALUE "G".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
