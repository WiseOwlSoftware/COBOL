      *>--- conformance-case
      *> id: r85-usage-source-without-column
      *> rules: [1985-SR-XIII.3.9.3-8]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-usage-source-without-column-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR8 a: "If the USAGE clause appears in a
      *> format 3 entry, that entry must define a printable item." The
      *> entry has the SOURCE clause and no COLUMN NUMBER clause, which
      *> Table 1 of SR11 permits, so it defines no printable item.
      *> Fails if the USAGE clause is checked by Table 1 alone, whose
      *> row for SOURCE permits it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85USRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85USRC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC 9 VALUE 5.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
<<         02  PIC 9 SOURCE W-N USAGE DISPLAY.
           02  COLUMN 3 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
