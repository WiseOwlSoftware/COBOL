      *>--- conformance-case
      *> id: 2014-SR-13_8_5_1_3-p3
      *> rules: [2014-SR-13.8.5.1.3-p3]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.8.5.1.3 p3 (Physical subdivisions of a report). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r33 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. TWICER INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS TWICER
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. DBL.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P-IN  PIC 9(5).
       01  P-OUT PIC 9(5).
       PROCEDURE DIVISION USING P-IN RETURNING P-OUT.
           COMPUTE P-OUT = P-IN * 2.
       END METHOD DBL.
       END OBJECT.
       END CLASS TWICER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS TWICER
           CLASS BASE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "INL.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC 999 VALUE 123.
       01  WS-R   PIC ZZZZ9.
       01  OBJ USAGE OBJECT REFERENCE TWICER.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 R-NUM  COLUMN 1 PIC 999 SOURCE WS-NUM.
       01  TOTAL-LINE TYPE IS CONTROL FOOTING FINAL
           LINE NUMBER IS PLUS 1.
           05 R-TOTAL COLUMN 1 PIC 9(5) SUM R-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE TWICER "NEW" RETURNING OBJ
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DETAIL-LINE
           MOVE OBJ :: "DBL" (R-TOTAL) TO WS-R
           DISPLAY "DBL " WS-R
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
