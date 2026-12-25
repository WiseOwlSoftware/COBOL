      *>--- conformance-case
      *> id: c13n2-column-on-group-entry
      *> rules: [SR-13.18.14.3-3, 2014-SR-13.18.14.2-3,
      *>    2002-SR-13.16.14.2-3, 1985-SR-XIII.3.11.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13n2-column-on-group-entry-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3: "The COLUMN clause may be specified only in an
      *> elementary entry." (§1985:XIII.3.11.3 SR1: "The COLUMN NUMBER
      *> clause can be specified only at the elementary level within a
      *> report group.")
      *> A group entry writes COLUMN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C288DD5F1C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13n2col.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R1.
       REPORT SECTION.
       RD R1 PAGE LIMIT 20 LINES.
       01 D1 TYPE DE.
<<        03 LINE PLUS 1 COLUMN 1.
             05 COLUMN 5 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
