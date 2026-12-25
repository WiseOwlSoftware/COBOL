      *>--- conformance-case
      *> id: r85-second-printable-item-without-line-control
      *> rules: [1985-SR-XIII.3.15.3-8]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.15.3 SR8: "Every entry that defines a printable
      *> item (see page XIII-42, The COLUMN NUMBER Clause) must either
      *> contain a LINE NUMBER clause, or be subordinate to an entry
      *> that contains a LINE NUMBER clause." The program without the
      *> violation; the control of
      *> r85-second-printable-item-without-line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85D6C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85D6C.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X VALUE "A".
               10  COLUMN 5 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
