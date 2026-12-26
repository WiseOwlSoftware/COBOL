      *>--- conformance-case
      *> id: sum-clause-in-a-report-footing-85
      *> rules: [1985-SR-XIII.3.19.3-3, 1985-SR-XIII.3.9.3-10]
      *> flag: {kind: syntax, at: [85]}
      *> control: sum-clause-in-a-report-footing-85-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.19.3 SR3: "A SUM clause can appear only in the
      *> description of a control footing report group."
      *> §1985:XIII.3.9.3 SR10 allows it there alone too. The SUM
      *> clause stands in a report footing. Fails if SUM is refused in
      *> a detail group alone, or accepted in every footing, as COBOL
      *> 2002 does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1203SRFF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "m12rw.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE W-N.
       01  TYPE REPORT FOOTING LINE PLUS 1.
<<         05  COLUMN 1 PIC 9(5) SUM W-N.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
