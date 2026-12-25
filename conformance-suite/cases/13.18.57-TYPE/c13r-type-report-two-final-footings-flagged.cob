      *>--- conformance-case
      *> id: c13r-type-report-two-final-footings-flagged
      *> rules: [2002-SR-13.16.55.2-14, 2014-SR-13.18.57.2-14,
      *>     SR-13.18.57.3-14, 1985-SR-XIII.3.20.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13r-type-report-groups-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR14 "At most one CONTROL HEADING and at most
      *> one CONTROL FOOTING may be defined for each control data item or
      *> FINAL of the CONTROL clause for any given report."
      *> FINAL has two CONTROL FOOTING groups.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RR2FF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13rrty.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CX PIC X(6) VALUE "A".
       01  CY PIC X VALUE "B".
       01  CZ PIC X VALUE "C".
       01  K PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL CX CY
           PAGE LIMIT 30 LINES HEADING 1 FIRST DETAIL 5
           LAST DETAIL 20 FOOTING 25.
       01  TYPE RH LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "R".
       01  TYPE PH LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "P".
       01  TYPE CH FINAL LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "K".
       01  TYPE CH CX LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "H".
       01  TYPE CH CY LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "I".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "E".
       01  TYPE CF CY LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "F".
       01  TYPE CF CX LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "G".
       01  TYPE CF FINAL LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "L".
       01  TYPE PF LINE 27.
           03 COLUMN 1 PIC X VALUE "Q".
       01  TYPE RF LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "S".
<<     01  TYPE CF FINAL LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "E".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
