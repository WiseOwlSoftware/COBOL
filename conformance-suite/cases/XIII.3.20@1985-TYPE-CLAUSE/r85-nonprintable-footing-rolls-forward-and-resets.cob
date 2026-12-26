      *>--- conformance-case
      *> id: r85-nonprintable-footing-rolls-forward-and-resets
      *> rules: [1985-GR-XIII.3.20.4-10, 1985-GR-XIII.3.19.4-5]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.20.4 GR10: a control footing's sum counters are
      *> "rolled forward" (b), its USE procedure is executed (c), and "if
      *> the report group is not printable, the report writer control
      *> system next executes the step described in paragraph 10f below":
      *> it "resets those sum counters that are to be reset" (f).
      *> CF-A has no LINE and no COLUMN clause, so it is not printable.
      *> Its counter is 005 at the first break and 007 at the second, and
      *> TOT-F has both, 012. Fails if the counter of the footing that is
      *> not presented is not reset (012 at the second break), or not
      *> rolled forward.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ENPF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ENPF.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  KA      PIC X VALUE "1".
       01  WS-AMT  PIC 99.
       01  TOTAL   PIC 999.
       01  TOTAL-X REDEFINES TOTAL PIC X(3).
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL KA.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       01  CF-A TYPE CF KA.
           02  TOT-A PIC 999 SUM WS-AMT.
       01  CF-F TYPE CF FINAL LINE PLUS 1.
           02  TOT-F COLUMN 1 PIC 999 SUM TOT-A.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE BEFORE REPORTING CF-A.
       D-1-P.
           MOVE TOT-A TO TOTAL.
           DISPLAY "FOOTING OF KA    " TOTAL-X.
       D-2 SECTION.
           USE BEFORE REPORTING CF-F.
       D-2-P.
           MOVE TOT-F TO TOTAL.
           DISPLAY "FOOTING OF FINAL " TOTAL-X.
       END DECLARATIVES.
       MAIN-S SECTION.
       P1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           MOVE 5 TO WS-AMT.
           GENERATE DE-1.
           MOVE "2" TO KA.
           MOVE 7 TO WS-AMT.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
