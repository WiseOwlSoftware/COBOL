      *>--- conformance-case
      *> id: 2014-SR-13_18_14_2-3
      *> rules: [SR-13.18.14.3-3, 2014-SR-13.18.14.2-3,
      *>    2002-SR-13.16.14.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_14_2-3-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR3: "The COLUMN clause may be specified only in
      *> an elementary entry. The entry shall also contain a LINE clause or
      *> shall be subordinate to an entry containing a LINE clause."
      *> (§2002:13.16.14.2 SR3 and §2014:13.18.14.2 SR3 say the same.)
      *> This leg: a group entry has a COLUMN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "r.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 20 COLUMNS.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
<<             05  COLUMN 3.
                   07  COLUMN 5 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
