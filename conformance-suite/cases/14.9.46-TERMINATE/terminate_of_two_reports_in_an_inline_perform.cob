      *>--- conformance-case
      *> id: terminate_of_two_reports_in_an_inline_perform
      *> rules: [SR-14.9.46.3-3]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.46.3 SR3 bars a TERMINATE statement of more than one
      *> report-name in "an exception checking PERFORM statement" only.
      *> The one here stands in an inline PERFORM statement with no WHEN
      *> phrase. By §2023:14.9.46.4 GR4 it is as though one statement
      *> were written for each report-name, in the order written, so the
      *> report footing of R1 is presented first, then that of R2.
      *> Fails if the list is refused in every inline PERFORM statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TERMINL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORTS ARE R1 R2.
       REPORT SECTION.
       RD  R1.
       01  R1-DT TYPE DETAIL.
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(5) VALUE "R1-DT".
       01  R1-RF TYPE REPORT FOOTING.
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(5) VALUE "R1-RF".
       RD  R2.
       01  R2-DT TYPE DETAIL.
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(5) VALUE "R2-DT".
       01  R2-RF TYPE REPORT FOOTING.
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(5) VALUE "R2-RF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING R1-RF.
       D1-P.
           DISPLAY "R1 FOOTING".
       D2 SECTION.
           USE BEFORE REPORTING R2-RF.
       D2-P.
           DISPLAY "R2 FOOTING".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPT-FILE
           INITIATE R1 R2
           GENERATE R1-DT
           GENERATE R2-DT
           PERFORM 1 TIMES
               TERMINATE R1 R2
           END-PERFORM
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
