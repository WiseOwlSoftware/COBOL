      *>--- conformance-case
      *> id: r85-line-counter-qualified-by-file-control
      *> rules: [1985-SR-XIII.3.5.3-3]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.5.3 SR3: "Report-name-1 is the highest
      *> permissible qualifier that may be specified for LINE-COUNTER,
      *> PAGE-COUNTER, and all data-names defined within the Report
      *> Section." The program without the violation; the control of
      *> r85-line-counter-qualified-by-file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RJC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RJC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 60 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE W-N.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           MOVE LINE-COUNTER OF RPT TO W-N.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
