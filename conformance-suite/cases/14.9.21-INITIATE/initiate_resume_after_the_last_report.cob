      *>--- conformance-case
      *> id: initiate_resume_after_the_last_report
      *> rules: [GR-14.9.21.4-5, 2014-GR-14.9.20.3-5,
      *>    2002-GR-14.8.20.3-5]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.21.4 GR5 (§2014:14.9.20.3 GR5, §2002:14.8.20.3 GR5):
      *> "If an implicit INITIATE statement results in the execution of
      *> a declarative procedure that executes a RESUME statement with
      *> the NEXT STATEMENT phrase, processing resumes at the next
      *> implicit INITIATE statement, if any."
      *> R-B is active, so INITIATE R-A R-B raises EC-REPORT-ACTIVE at
      *> its last report-name. No implicit INITIATE follows, so the
      *> program goes on behind the statement. The declarative has run
      *> once, R-A has been initiated (its PAGE-COUNTER is 1 again) and
      *> R-B has kept its PAGE-COUNTER, 7.
      *> Fails if the program does not go on after the statement, or if
      *> a report-name of the list is initiated again: R-A and R-B are
      *> active by then and the declarative would run again.
       >>TURN EC-REPORT-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INIRESL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTA ASSIGN TO "iniresla.rpt".
           SELECT RPTB ASSIGN TO "inireslb.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPTA REPORT IS R-A.
       FD RPTB REPORT IS R-B.
       WORKING-STORAGE SECTION.
       01 PC-E PIC Z9.
       REPORT SECTION.
       RD R-A.
       01 DA TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DA".
       RD R-B.
       01 DB TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DB".
       PROCEDURE DIVISION.
       DECLARATIVES.
       UA SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-ACTIVE.
       UA-P.
           DISPLAY "DECLARATIVE".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       M-P.
           OPEN OUTPUT RPTA RPTB.
           INITIATE R-B.
           MOVE 5 TO PAGE-COUNTER OF R-A.
           MOVE 7 TO PAGE-COUNTER OF R-B.
           INITIATE R-A R-B
           DISPLAY "AFTER THE STATEMENT".
           MOVE PAGE-COUNTER OF R-A TO PC-E.
           DISPLAY "PAGE OF R-A " PC-E.
           MOVE PAGE-COUNTER OF R-B TO PC-E.
           DISPLAY "PAGE OF R-B " PC-E.
           TERMINATE R-A R-B.
           CLOSE RPTA RPTB.
           STOP RUN.
