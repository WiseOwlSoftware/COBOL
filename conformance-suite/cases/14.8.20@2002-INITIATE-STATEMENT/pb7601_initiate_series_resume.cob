      *>--- conformance-case
      *> id: pb7601_initiate_series_resume
      *> rules: [2002-GR-14.8.20.3-5, 2002-GR-14.8.20.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7601 (sweep) - INITIATE R-1 R-2 is a separate
      *> INITIATE per report-name, and "If an implicit INITIATE
      *> statement results in the execution of a declarative procedure
      *> that executes a RESUME statement with the NEXT STATEMENT
      *> phrase, processing resumes at the next implicit INITIATE
      *> statement, if any":
      *>   cite.py: OK  §2002:14.8.20.3 GR5
      *> R-1 is already active, so its implicit INITIATE sets
      *> EC-REPORT-ACTIVE to exist, enabled here by >>TURN:
      *>   cite.py: OK  §2002:14.8.20.3 GR2
      *> The declarative resumes, and R-2's implicit INITIATE runs: the
      *> GENERATE of DET-2 then prints its line (R-2's LINE-COUNTER
      *> 01). Fails if the resume skips R-2's INITIATE: the GENERATE
      *> of an inactive report prints nothing (LC 00).
       >>TURN EC-REPORT-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSMBR7.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rsmbr7.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT
           REPORTS ARE R-1 R-2.
       WORKING-STORAGE SECTION.
       01 L2      PIC 99.
       01 L2X REDEFINES L2 PIC XX.
       REPORT SECTION.
       RD R-1 PAGE LIMIT IS 20 LINES.
       01 DET-1 TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X(2) VALUE "D1".
       RD R-2 PAGE LIMIT IS 20 LINES.
       01 DET-2 TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X(2) VALUE "D2".
       PROCEDURE DIVISION.
       DECLARATIVES.
       ACT-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-ACTIVE.
       ACT-ERR-P.
           DISPLAY "EC-REPORT-ACTIVE"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           INITIATE R-1 R-2.
           DISPLAY "AFTER INITIATE".
           GENERATE DET-2.
           MOVE LINE-COUNTER OF R-2 TO L2.
           DISPLAY "R-2 LC " L2X.
           TERMINATE R-1 R-2.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
