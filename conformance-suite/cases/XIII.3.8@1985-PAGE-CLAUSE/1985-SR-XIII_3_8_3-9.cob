      *>--- conformance-case
      *> id: 1985-SR-XIII_3_8_3-9
      *> rules: [1985-SR-XIII.3.8.3-9]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XIII_3_8_3-9-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.8.3 SR9: "All report groups must be described
      *> such that they can be presented on one page." The first report
      *> group has one line. The page has three lines, and the second
      *> line of the second group is three lines below its first: that
      *> group takes four.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RLF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RLF.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 3 LINES.
       01  DE1 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "Q".
       01  DET TYPE DETAIL.
           05  LINE PLUS 1 COLUMN 1 PIC XX VALUE "L1".
<<         05  LINE PLUS 3 COLUMN 1 PIC XX VALUE "L2".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
