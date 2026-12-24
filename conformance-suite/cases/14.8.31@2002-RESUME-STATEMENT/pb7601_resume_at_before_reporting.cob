      *>--- conformance-case
      *> id: pb7601_resume_at_before_reporting
      *> rules: [2002-GR-14.8.31.3-3, 2002-GR-14.8.45.3-9]
      *> accept: [2002]
      *> requires: [A.1-159]
      *> source-format: fixed
      *> output-file: {name: rsmbr2.txt,
      *>    expected: pb7601_resume_at_before_reporting.exp}
      *>---
      *> kb/Work PB7601 - RESUME AT procedure-name in a USE BEFORE
      *> REPORTING declarative ends the GENERATE that performed it
      *> (§2002:14.8.45.3 GR9, "implicitly performed on each occasion
      *> that the named report group is processed") and transfers
      *> control "as if a GO TO procedure-name-1 were executed":
      *>   cite.py: OK  §2002:14.8.31.3 GR3
      *> Expected: the first GENERATE prints K = 1 (LC 01). The
      *> second's declarative sets K = 2 and resumes at RECOVER: the
      *> group is not produced (LC still 01 there) and the DISPLAY
      *> after the GENERATE does not run. The third GENERATE prints
      *> K = 3 on line 2 (LC 02). The file holds 1 and 3.
      *> Fails if the GENERATE goes on after the declarative (a line
      *> for K = 2), or if control does not reach RECOVER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSMBR2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rsmbr2.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT
           REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 K       PIC 9 VALUE 0.
       01 L2      PIC 99.
       01 L2X REDEFINES L2 PIC XX.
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
               DISPLAY "DECLARATIVE RESUMES AT RECOVER"
               RESUME AT RECOVER
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           MOVE LINE-COUNTER TO L2.
           DISPLAY "LC " L2X.
           GENERATE DET-1.
           DISPLAY "NOT REACHED".
       RECOVER.
           MOVE LINE-COUNTER TO L2.
           DISPLAY "RECOVER LC " L2X.
           GENERATE DET-1.
           MOVE LINE-COUNTER TO L2.
           DISPLAY "LC " L2X.
           TERMINATE R-1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
