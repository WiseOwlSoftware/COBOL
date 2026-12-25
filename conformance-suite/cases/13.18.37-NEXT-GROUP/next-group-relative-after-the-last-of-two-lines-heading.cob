      *>--- conformance-case
      *> id: next-group-relative-after-the-last-of-two-lines-heading
      *> rules: [SR-13.18.37.3-7, 2014-SR-13.18.37.2-7,
      *>    2002-SR-13.16.35.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: next_group_relative_after_a_group_of_two_lines
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.3 SR7 (§2014:13.18.37.2 SR7, §2002:13.16.35.2
      *> SR7): "a) If the current report group is a report heading, the
      *> minimum last line number of the report group plus integer-2
      *> shall be less than the FIRST DETAIL integer."
      *> The last line number of the heading is 3. 3 plus 2 is 5, the
      *> FIRST DETAIL integer. A compiler that adds 2 to the first
      *> line, 2, accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGRH2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ngrh2.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES FIRST DETAIL 5 FOOTING 20.
<<     01  H TYPE RH NEXT GROUP PLUS 2.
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
