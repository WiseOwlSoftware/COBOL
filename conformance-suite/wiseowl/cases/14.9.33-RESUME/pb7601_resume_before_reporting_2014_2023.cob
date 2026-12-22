      *>--- conformance-case
      *> id: pb7601_resume_before_reporting_2014_2023
      *> rules: [GR-14.9.33.4-2, GR-14.9.49.4-9, 2014-DOC-A.4.11-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> output-file: {name: rsmbr5.txt,
      *>    expected: pb7601_resume_before_reporting_2014_2023.exp}
      *>---
      *> Determination D-RESUME-BEFORE-REPORTING (docs/conformance/3,
      *> kb/Work PB7601): COBOL-2014 and COBOL-2023 place the implicit
      *> CONTINUE of RESUME AT NEXT STATEMENT only when "an exception
      *> condition caused an exception processing procedure to be
      *> executed" or a PERFORM executed the declarative:
      *>   cite.py: OK  §2023:14.9.33.4 GR2a
      *>   cite.py: OK  §2023:14.9.33.4 GR2b
      *> A USE BEFORE REPORTING declarative is "implicitly performed
      *> on each occasion that the named report group is processed"
      *> (§2023:14.9.49.4 GR9), which is neither. WiseOwl COBOL keeps
      *> the COBOL-2002 rule (§2002:14.8.31.3 GR2): the RESUME ends
      *> the GENERATE. Expected as in conformance:cases/14.8.31@2002-
      *> RESUME-STATEMENT/pb7601_resume_next_before_reporting: LC 01,
      *> 01, 02; the file holds 1 and 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSMBR5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rsmbr5.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT
           REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 K       PIC 9 VALUE 0.
       01 L2      PIC 99.
       REPORT SECTION.
       RD R-1 PAGE LIMIT IS 20 LINES.
       01 DET-1 TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC 9 SOURCE IS K.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR-DE SECTION. USE BEFORE REPORTING DET-1.
       BR-DE-P.
           ADD 1 TO K
           IF K = 2
               DISPLAY "DECLARATIVE RESUMES"
               RESUME AT NEXT STATEMENT
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           MOVE LINE-COUNTER TO L2.
           DISPLAY "LC " L2.
           GENERATE DET-1.
           MOVE LINE-COUNTER TO L2.
           DISPLAY "LC " L2.
           GENERATE DET-1.
           MOVE LINE-COUNTER TO L2.
           DISPLAY "LC " L2.
           TERMINATE R-1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
