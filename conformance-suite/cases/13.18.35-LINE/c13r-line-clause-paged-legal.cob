      *>--- conformance-case
      *> id: c13r-line-clause-paged-legal
      *> rules: [2002-SR-13.16.33.2-3, 2014-SR-13.18.35.2-3,
      *>     SR-13.18.35.3-3, 2002-SR-13.16.33.2-4,
      *>     2014-SR-13.18.35.2-4, SR-13.18.35.3-4,
      *>     2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>     SR-13.18.35.3-6, 2002-SR-13.16.33.2-7,
      *>     2014-SR-13.18.35.2-7, SR-13.18.35.3-7,
      *>     2002-SR-13.16.33.2-8, 2014-SR-13.18.35.2-8,
      *>     SR-13.18.35.3-8, 1985-SR-XIII.3.15.3-1,
      *>     1985-FMT-XIII.3.15.2, 1985-SR-XIII.3.15.3-2,
      *>     1985-SR-XIII.3.15.3-4, 1985-SR-XIII.3.8.3-8,
      *>     1985-SR-XIII.3.15.3-3, 1985-SR-XIII.3.15.3-6,
      *>     1985-SR-XIII.3.15.3-7, 2002-SR-13.16.33.2-5, 2014-SR-13.18.35.2-5, SR-13.18.35.3-5,
      *>    1985-SR-XIII.3.15.3-5]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The nearest legal forms, in a report divided into pages, of the
      *> LINE clause syntax rules whose violations are the flagged tests
      *> c13r-line-paged-*: each of those is this report with the marked
      *> line changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RLNPL.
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
