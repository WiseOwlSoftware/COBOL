      *>--- conformance-case
      *> id: pb1224-report-column-without-line
      *> rules: [SR-13.15.3-9, SR-13.18.14.3-3, 2014-SR-13.15.2-9,
      *>    2014-SR-13.18.14.2-3, 2002-SR-13.16.14.2-3,
      *>    1985-SR-XIII.3.11.3-1, 2002-SR-13.13.2-9]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb1224-report-column-without-line-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      * §2023:13.18.14.3 SR3: "The COLUMN clause may be specified only in
      * an elementary entry. The entry shall also contain a LINE clause or
      * shall be subordinate to an entry containing a LINE clause."
      * (§2002:13.16.14.2 SR3 and §2014:13.18.14.2 SR3 say the same.)
      * This leg: the entry neither contains a LINE clause nor is
      * subordinate to one that does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1224REPORTCOLUMNWI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1224REPORTCOLUMNWI.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE.
<<         03  COLUMN 10 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
