      *>--- conformance-case
      *> id: c13r-line-paged-integer-2-beyond-limit-flagged
      *> rules: [2002-SR-13.16.33.2-3, 2014-SR-13.18.35.2-3,
      *>     SR-13.18.35.3-3, 1985-SR-XIII.3.15.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13r-line-clause-paged-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR3 "Neither integer-1 nor integer-2 shall
      *> exceed the page limit, or 9999 if the report is not divided into
      *> pages."
      *> Integer-2 is 21 and the page limit 20.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RLN02.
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
<<         03  LINE PLUS 21.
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
