      *>--- conformance-case
      *> id: pb7726-code-names-no-item
      *> rules: [2002-FMT-13.16.12.1, FMT-13.18.12.2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7726_conforming_twins
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The CODE clause names literal-1 or identifier-1
      *> (§2002:13.16.12.1, §2014:13.18.12.1, §2023:13.18.12.2), and a
      *> reference "uniquely identifies" a resource (§2002:8.4.1,
      *> §2014:8.4.1, §2023:8.4.2.1). No entry of the program is named
      *> NO-SUCH-ITEM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "pb7726r.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  RPT-CODE PIC XX VALUE "AB".
       REPORT SECTION.
<<     RD  RPT CODE IS NO-SUCH-ITEM.
       01  LN TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END".
           STOP RUN.
