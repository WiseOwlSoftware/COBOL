      *>--- conformance-case
      *> id: report-name-not-global-in-the-middle-program-85
      *> rules: [1985-GR-X.4.4.1-p1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:X.4.4.1 p1: "the report description entry in the Report
      *> Section determines whether a report-name is a local name or a
      *> global name"
      *> §1985:X.4.4.4 GR1: "If the report description entry contains
      *> the GLOBAL clause, the special registers LINE-COUNTER and
      *> PAGE-COUNTER are global names."
      *> The outer program RNO and the middle one RNM each describe a
      *> report R; only the R of RNO is global. RNO sets its
      *> PAGE-COUNTER to 5, RNM its own to 8. The inner program RNI
      *> describes no report, so its R is the one of RNO: 5. RNM sees
      *> its own: 8.
      *> A compiler that lets RNI see the local report of RNM prints 8
      *> for it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFO ASSIGN TO "RNO.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFO REPORT IS R.
       WORKING-STORAGE SECTION.
       01  E PIC Z9.
       REPORT SECTION.
       RD  R GLOBAL PAGE LIMIT IS 20 LINES.
       01  DTO TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT RFO.
           INITIATE R.
           MOVE 5 TO PAGE-COUNTER OF R.
           CALL "RNM".
           MOVE PAGE-COUNTER OF R TO E.
           DISPLAY "OUTER " E.
           TERMINATE R.
           CLOSE RFO.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFM ASSIGN TO "RNM.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFM REPORT IS R.
       WORKING-STORAGE SECTION.
       01  E PIC Z9.
       REPORT SECTION.
       RD  R PAGE LIMIT IS 20 LINES.
       01  DTM TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(6) VALUE "MIDDLE".
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT RFM.
           INITIATE R.
           MOVE 8 TO PAGE-COUNTER OF R.
           CALL "RNI".
           MOVE PAGE-COUNTER OF R TO E.
           DISPLAY "MIDDLE " E.
           TERMINATE R.
           CLOSE RFM.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC Z9.
       PROCEDURE DIVISION.
       M-P.
           MOVE PAGE-COUNTER OF R TO E.
           DISPLAY "INNER " E.
           EXIT PROGRAM.
       END PROGRAM RNI.
       END PROGRAM RNM.
       END PROGRAM RNO.
