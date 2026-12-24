      *>--- conformance-case
      *> id: pb7601_resume_next_before_reporting
      *> rules: [2002-GR-14.8.31.3-2, 2002-GR-14.8.45.3-9]
      *> accept: [2002]
      *> requires: [A.1-159]
      *> source-format: fixed
      *> output-file: {name: rsmbr1.txt,
      *>    expected: pb7601_resume_next_before_reporting.exp}
      *>---
      *> kb/Work PB7601 - RESUME AT NEXT STATEMENT in a USE BEFORE
      *> REPORTING declarative ends the GENERATE that performed it.
      *> The declarative is "implicitly performed on each occasion
      *> that the named report group is processed":
      *>   cite.py: OK  §2002:14.8.45.3 GR9
      *> so the GENERATE is the statement executing when control went
      *> to the declarative, and RESUME NEXT STATEMENT sends control to
      *> "an implicit CONTINUE statement that immediately follows the
      *> end of the statement that was executing when control was
      *> transferred to the declarative":
      *>   cite.py: OK  §2002:14.8.31.3 GR2
      *> The declarative runs "Before the processing of any LINE
      *> clauses defined for the report group", so the abandoned
      *> group places no line and LINE-COUNTER does not move for it:
      *>   cite.py: OK  §2002:14.8.45.3 GR9d
      *> Expected: the first GENERATE prints K = 1 on line 1 (LC 01).
      *> The second's declarative sets K = 2 and resumes: no line,
      *> LC stays 01, and the DISPLAY after the GENERATE runs. The
      *> third prints K = 3 on line 2 (LC 02). The file holds 1 and 3.
      *> Fails if the GENERATE goes on after the declarative (LC 02,
      *> then 03, and a line 2 in the file), or if control skips the
      *> statement after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSMBR1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rsmbr1.txt".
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
           DISPLAY "LC " L2X.
           GENERATE DET-1.
           MOVE LINE-COUNTER TO L2.
           DISPLAY "LC " L2X.
           GENERATE DET-1.
           MOVE LINE-COUNTER TO L2.
           DISPLAY "LC " L2X.
           TERMINATE R-1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
