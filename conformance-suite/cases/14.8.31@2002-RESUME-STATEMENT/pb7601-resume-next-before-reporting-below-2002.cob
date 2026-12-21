      *>--- conformance-case
      *> id: pb7601-resume-next-before-reporting-below-2002
      *> rules: [2002-GR-14.8.31.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The REJECT half of conformance:cases/14.8.31@2002-RESUME-
      *> STATEMENT/pb7601_resume_next_before_reporting (kb/Work
      *> PB7601). The RESUME statement is an ISO/IEC 1989:2002
      *> introduction, so at COBOL-85 this source does not describe a
      *> program: the compiler refuses it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSMBR1N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rsmbr1n.txt".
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
