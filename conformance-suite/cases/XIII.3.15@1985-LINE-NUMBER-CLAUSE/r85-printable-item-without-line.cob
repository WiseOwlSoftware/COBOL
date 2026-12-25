      *>--- conformance-case
      *> id: r85-printable-item-without-line
      *> rules: [1985-SR-XIII.3.15.3-8]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-printable-item-without-line-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.15.3 SR8: "Every entry that defines a printable
      *> item (see page XIII-42, The COLUMN NUMBER Clause) must either
      *> contain a LINE NUMBER clause, or be subordinate to an entry
      *> that contains a LINE NUMBER clause." Neither the entry of the
      *> printable item nor the entry it is subordinate to has a LINE
      *> NUMBER clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RRF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RRF.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL.
<<         05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
