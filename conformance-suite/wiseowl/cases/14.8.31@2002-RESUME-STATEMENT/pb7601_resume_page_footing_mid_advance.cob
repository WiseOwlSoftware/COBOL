      *>--- conformance-case
      *> id: pb7601_resume_page_footing_mid_advance
      *> rules: [2002-GR-14.8.31.3-2, 2002-GR-14.8.45.3-9]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> Determination D-RESUME-BEFORE-REPORTING (docs/conformance/3,
      *> kb/Work PB7601): a RESUME in a page footing's USE BEFORE
      *> REPORTING declarative, reached inside the page advance a
      *> detail's failed page fit causes, ends the GENERATE there
      *> (§2002:14.8.31.3 GR2): nothing of the advance after the
      *> declarative is performed. The page footing's declarative runs
      *> "just before the named report group is produced":
      *>   cite.py: OK  §2002:14.8.45.3 GR8
      *> Expected: two details fill lines 1 and 2 (LAST DETAIL 2). The
      *> third does not fit; the page footing's declarative runs first
      *> (K = 1) and resumes: no page footing, no new page, no detail,
      *> so LINE-COUNTER stays 02 and PAGE-COUNTER 01. The fourth does
      *> not fit either; the declarative (K = 2) completes, the page
      *> advance runs and the detail goes on line 1 of page 2.
      *> Fails if the advance goes on after the resume (PC 02 at the
      *> third GENERATE).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSMBR8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rsmbr8.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT
           REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 K       PIC 9 VALUE 0.
       01 L2      PIC 99.
       01 P2      PIC 99.
       REPORT SECTION.
       RD R-1 PAGE LIMIT IS 5 LINES
              FIRST DETAIL 1 LAST DETAIL 2 FOOTING 3.
       01 DET-1 TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       01 PF-1 TYPE PF LINE 5.
           03 COLUMN 1 PIC X(2) VALUE "PF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR-PF SECTION. USE BEFORE REPORTING PF-1.
       BR-PF-P.
           ADD 1 TO K
           DISPLAY "PF DECLARATIVE " K
           IF K = 1
               RESUME AT NEXT STATEMENT
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           PERFORM 4 TIMES
               GENERATE DET-1
               MOVE LINE-COUNTER TO L2
               MOVE PAGE-COUNTER TO P2
               DISPLAY "LC " L2 " PC " P2
           END-PERFORM.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
