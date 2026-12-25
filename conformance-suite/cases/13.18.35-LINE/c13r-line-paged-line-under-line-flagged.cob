      *>--- conformance-case
      *> id: c13r-line-paged-line-under-line-flagged
      *> rules: [2002-SR-13.16.33.2-4, 2014-SR-13.18.35.2-4,
      *>     SR-13.18.35.3-4, 1985-SR-XIII.3.15.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13r-line-clause-paged-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR4 "Within a given report group description
      *> entry, an entry that contains a LINE clause shall not have a
      *> subordinate entry that also contains a LINE clause."
      *> The entry of level 03 has a LINE clause and so has its
      *> subordinate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RLN05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13rlin.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 CONTROL IS CX
           PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  TYPE RH.
           03  LINE 2.
               05  COLUMN 1 PIC X VALUE "A".
       01  TYPE PH.
           03  LINE 3.
               05  COLUMN 1 PIC X VALUE "A".
       01  TYPE CH CX.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "A".
       01  D1 TYPE DE.
           03  LINE 7.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE 8.
               05  COLUMN 1 PIC X VALUE "A".
       01  D3 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "A".
       01  D4 TYPE DE.
           03  LINE PLUS 1.
<<             05  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       01  D5 TYPE DE.
           03  LINE 14.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "A".
       01  D6 TYPE DE.
           03  LINE 10.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE 12.
               05  COLUMN 1 PIC X VALUE "A".
       01  TYPE PF.
           03  LINE 19.
               05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
