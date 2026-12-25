      *>--- conformance-case
      *> id: pb485-level-66-report-group
      *> rules: [SR-13.15.3-3, SR-13.18.33.3-4, 2014-SR-13.15.2-3,
      *>    2014-SR-13.18.33.2-4, 2002-SR-13.16.31.2-4,
      *>    1985-SR-XIII.3.14.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: level-77-in-a-report-group-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.33.3 SR4 (§2014:13.18.33.2 SR4, §2002:13.16.31.2
      *> SR4): "Report group description entries that are subordinate to
      *> an RD entry shall have level-numbers with the values 1 through
      *> 49." Only the level-number of the marked entry is wrong. The
      *> number 66 stands in other sections, so a compiler that uses
      *> their list of level-numbers accepts it. kb/Work PB485.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb485n4.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       REPORT SECTION.
       RD  R-1.
       01  DET-A TYPE DE LINE PLUS 1.
<<     66  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
