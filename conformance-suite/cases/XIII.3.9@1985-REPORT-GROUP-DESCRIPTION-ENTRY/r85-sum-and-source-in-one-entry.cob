      *>--- conformance-case
      *> id: r85-sum-and-source-in-one-entry
      *> rules: [1985-SR-XIII.3.9.3-11]
      *> flag: {kind: syntax, at: [85]}
      *> control: c13d-rgd-sum-without-picture-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR11: "Table 1 below shows all permissible
      *> clause combinations for a format 3 entry", and "A blank
      *> indicates that the clause is not permitted." No row of the table
      *> has both SUM and SOURCE. The marked line adds a SOURCE clause to
      *> the SUM entry of a control footing. Fails if it is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KSS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "r7kss.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROL FINAL PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC 9 SOURCE N.
       01  TYPE CF FINAL.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 SUM N
<<                 SOURCE N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
