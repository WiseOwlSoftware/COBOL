      *>--- conformance-case
      *> id: r85-usage-over-no-printable-item-control
      *> rules: [1985-SR-XIII.3.9.3-8, 1985-SR-XIII.3.9.3-6,
      *>    1985-SR-XIII.3.9.3-10, 1985-SR-XIII.3.11.3-1,
      *>    1985-SR-XIII.3.15.3-8]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR8: "If the USAGE clause appears in a format
      *> 1 or format 2 entry, at least one subordinate entry must
      *> define a printable item." The program without the violation;
      *> the control of r85-usage-over-no-printable-item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RPC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RPC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE W-N.
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  USAGE IS DISPLAY.
               10  TOT COLUMN 9 PIC 9(5) SUM W-N.
           05  COLUMN 20 PIC X VALUE "T".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
