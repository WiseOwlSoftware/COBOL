      *>--- conformance-case
      *> id: g2call10_report_operand_refused-ok
      *> rules: [2002-SR-14.8.4.2-3, 2014-SR-14.9.4.2-3,
      *>    SR-14.9.4.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of g2call10_report_operand_refused: identifier-2
      *> is an item of the working-storage section, passed by
      *> reference, so the MOVE of the called program changes it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C10CM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "G2C10CM.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RR.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4) VALUE 1.
       REPORT SECTION.
       RD RR CONTROL FINAL PAGE LIMIT 20.
       01 TYPE DETAIL LINE 1.
          05 COLUMN 1 PIC 9(4) SOURCE W.
       01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
          05 SC COLUMN 1 PIC 9(4) SUM W.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "G2C10CS" USING W
           IF W = 5 DISPLAY "W IS 5" ELSE DISPLAY "W IS NOT 5" END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C10CS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC 9(4).
       PROCEDURE DIVISION USING LR.
       S1.
           MOVE 5 TO LR
           GOBACK.
       END PROGRAM G2C10CS.
       END PROGRAM G2C10CM.
