      *>--- conformance-case
      *> id: c13d-rgd-column-without-content
      *> rules: [SR-13.15.3-10, 2014-SR-13.15.2-10,
      *>     2002-SR-13.13.2-10, 1985-SR-XIII.3.9.3-11]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-rgd-column-without-content-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR10: an elementary entry with a COLUMN clause
      *> shall also contain a SOURCE, VALUE or SUM clause. The first
      *> entry of the line has one and the second has none. Fails if one
      *> such entry in the group is enough.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D461.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d461.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "A".
<<             03  COLUMN 3 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
