      *>--- conformance-case
      *> id: usage-comp-on-a-report-group-85
      *> rules: [1985-SR-XIII.3.21.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: usage-comp-on-a-report-group-85-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.21.3 SR3: "The USAGE clause for a report group
      *> item can specify only USAGE IS DISPLAY."
      *> The clause stands in the level 01 entry of the report group,
      *> which has no PICTURE clause; the printable item has no USAGE
      *> clause. Fails if the usage is checked only in entries with a
      *> PICTURE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1022E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M1022E.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
<<     01  D1 TYPE DE LINE PLUS 1 USAGE IS COMPUTATIONAL.
           02  COLUMN 1 PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
