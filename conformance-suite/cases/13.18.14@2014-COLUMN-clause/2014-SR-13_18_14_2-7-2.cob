      *>--- conformance-case
      *> id: 2014-SR-13_18_14_2-7-2
      *> rules: [2014-SR-13.18.14.2-7, 2002-SR-13.16.14.2-7,
      *>    SR-13.18.14.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: column_items_under_one_present_when
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.14.2 SR7 (§2002:13.16.14.2 SR7, §2023:13.18.14.3
      *> SR7): "Within a given report line, any two or more absolute
      *> items defined using column numbers that are not in increasing
      *> numerical order shall be subject to a different PRESENT WHEN
      *> clause."
      *> Column 3 stands after column 10. Only the first of the two
      *> items has a PRESENT WHEN clause. A compiler that is satisfied
      *> when one of the items has the clause accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLORD2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "colord2.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 20 COLUMNS.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 10 PIC X VALUE "A" PRESENT WHEN WS-ON = 1.
<<             05  COLUMN 3 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
