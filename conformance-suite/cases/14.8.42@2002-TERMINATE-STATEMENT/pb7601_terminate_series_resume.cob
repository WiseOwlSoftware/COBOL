      *>--- conformance-case
      *> id: pb7601_terminate_series_resume
      *> rules: [2002-GR-14.8.42.3-4, 2002-GR-14.8.31.3-2]
      *> accept: [2002]
      *> requires: [A.1-159]
      *> source-format: fixed
      *> output-file: {name: rsmbr3a.txt,
      *>    expected: pb7601_terminate_series_resume.exp}
      *>---
      *> kb/Work PB7601 - TERMINATE R-1 R-2 is a separate TERMINATE per
      *> report-name, and "If an implicit TERMINATE statement results
      *> in the execution of a declarative procedure that executes a
      *> RESUME statement with the NEXT STATEMENT phrase, processing
      *> resumes at the next implicit TERMINATE statement, if any":
      *>   cite.py: OK  §2002:14.8.42.3 GR4
      *> R-1's report footing declarative resumes, so R-1's implicit
      *> TERMINATE ends before RF-1 is produced (§2002:14.8.31.3 GR2,
      *> §2002:14.8.45.3 GR9d): R-1's file holds D1 alone and its
      *> LINE-COUNTER stays 01. R-2's implicit TERMINATE then runs in
      *> full: its declarative runs, RF-2 is printed on the next line
      *> (LINE-COUNTER 02). The DISPLAY after the statement runs.
      *> Fails if RF-1 is printed (R-1 LC 02, RF1 in the file), or if
      *> the resume skips R-2's TERMINATE (no BEFORE RF2, R-2 LC 01).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSMBR3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT1 ASSIGN TO "rsmbr3a.txt".
           SELECT RPT2 ASSIGN TO "rsmbr3b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT1
           REPORT IS R-1.
       FD RPT2
           REPORT IS R-2.
       WORKING-STORAGE SECTION.
       01 L2      PIC 99.
       01 L2X REDEFINES L2 PIC XX.
       REPORT SECTION.
       RD R-1.
       01 DET-1 TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X(2) VALUE "D1".
       01 RF-1 TYPE RF LINE PLUS 1.
           03 COLUMN 1 PIC X(3) VALUE "RF1".
       RD R-2.
       01 DET-2 TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X(2) VALUE "D2".
       01 RF-2 TYPE RF LINE PLUS 1.
           03 COLUMN 1 PIC X(3) VALUE "RF2".
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR-RF1 SECTION. USE BEFORE REPORTING RF-1.
       BR-RF1-P.
           DISPLAY "BEFORE RF1"
           RESUME AT NEXT STATEMENT.
       BR-RF2 SECTION. USE BEFORE REPORTING RF-2.
       BR-RF2-P.
           DISPLAY "BEFORE RF2".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT1 RPT2.
           INITIATE R-1 R-2.
           GENERATE DET-1.
           GENERATE DET-2.
           TERMINATE R-1 R-2.
           DISPLAY "AFTER TERMINATE".
           MOVE LINE-COUNTER OF R-1 TO L2.
           DISPLAY "R-1 LC " L2X.
           MOVE LINE-COUNTER OF R-2 TO L2.
           DISPLAY "R-2 LC " L2X.
           CLOSE RPT1 RPT2.
           DISPLAY "DONE".
           STOP RUN.
