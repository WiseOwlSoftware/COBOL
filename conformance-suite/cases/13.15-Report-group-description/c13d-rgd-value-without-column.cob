      *>--- conformance-case
      *> id: c13d-rgd-value-without-column
      *> rules: [SR-13.15.3-13, 2014-SR-13.15.2-13,
      *>     2002-SR-13.13.2-13, 1985-SR-XIII.3.9.3-11,
      *>     1985-SR-XIII.3.9.3-10]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-rgd-value-without-column-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR13: a COLUMN clause shall be specified in
      *> each elementary entry that has a VALUE clause. The first entry
      *> of the line has one and the second has none. Fails if one
      *> COLUMN clause in the group is enough.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D464.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d464.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "A".
<<             03  PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
