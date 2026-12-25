      *>--- conformance-case
      *> id: report_stays_active_until_terminate
      *> rules: [SR-13.8.4-p2, 2014-SR-13.8.3-p2, 2002-SR-13.7.3-p2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11, A.4.12]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:13.8.4 p2 (SR-13.8.4-p2): "An RD entry
      *> shall be followed by one or more report group description
      *> entries. The RD entry and the report group description entries
      *> that follow fully describe one report."
      *> Only a successful TERMINATE makes a report inactive: after a
      *> CLOSE without one, TERMINATE raises nothing, and a second
      *> TERMINATE raises EC-REPORT-INACTIVE.
       >>TURN EC-REPORT-INACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPSTATE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "RPSTATE.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DE-GRP TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC XX VALUE "DE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       HI SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-INACTIVE.
       HI-P.
           DISPLAY "INACTIVE".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           OPEN OUTPUT RPT
           DISPLAY "TERMINATE BEFORE INITIATE"
           TERMINATE R1
           INITIATE R1
           CLOSE RPT
           DISPLAY "TERMINATE AFTER CLOSE"
           TERMINATE R1
           DISPLAY "TERMINATE AGAIN"
           TERMINATE R1
           DISPLAY "DONE"
           STOP RUN.
