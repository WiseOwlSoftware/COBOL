      *>--- conformance-case
      *> id: c13r-line-paged-line-above-upper-limit-flagged
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>     SR-13.18.35.3-6, 1985-SR-XIII.3.8.3-8,
      *>     2002-GR-13.16.55.3-7, 2014-GR-13.18.57.3-7,
      *>     GR-13.18.57.4-7, 1985-SR-XIII.3.15.3-1,
      *>    1985-GR-XIII.3.10.8-1]
      *> flag: {kind: syntax, at: {from: 85}, why: "the LINE clause
      *>    of the detail and the FIRST DETAIL phrase show it"}
      *> control: c13r-line-clause-paged-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR6 "Any absolute report lines shall be defined
      *> in such a way that no line appears above the upper limit or
      *> below the lower limit allowed for the report group."
      *> A detail group begins at FIRST DETAIL, line 4, and this line is
      *> 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RLN08.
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
<<         03  LINE 3.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE 8.
               05  COLUMN 1 PIC X VALUE "A".
       01  D3 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "A".
       01  D4 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "A".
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
