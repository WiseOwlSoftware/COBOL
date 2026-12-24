      *>--- conformance-case
      *> id: pb7601_resume_next_before_reporting_method
      *> rules: [2002-GR-14.8.31.3-2, 2002-GR-14.8.45.3-9]
      *> accept: [2002]
      *> requires: [A.1-159]
      *> source-format: fixed
      *> output-file: {name: rsmbr6.txt,
      *>    expected: pb7601_resume_next_before_reporting_method.exp}
      *>---
      *> kb/Work PB7601 - the method twin of
      *> pb7601_resume_next_before_reporting: a method is a source
      *> element with declaratives of its own, and its GENERATE
      *> performs its USE BEFORE REPORTING declarative implicitly:
      *>   cite.py: OK  §2002:14.8.45.3 GR9
      *> RESUME AT NEXT STATEMENT there ends the GENERATE:
      *>   cite.py: OK  §2002:14.8.31.3 GR2
      *> Expected as in the program case: LC 01, 01, 02; the file
      *> holds 1 and 3. Fails if the GENERATE goes on after the
      *> declarative (LC 02, 03).
       IDENTIFICATION DIVISION.
       CLASS-ID. RSMBR6K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rsmbr6.txt".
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
       METHOD-ID. M.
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
       MAIN-S SECTION.
       MAIN-P.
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
           GOBACK.
       END METHOD M.
       END OBJECT.
       END CLASS RSMBR6K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSMBR6.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RSMBR6K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE RSMBR6K.
       PROCEDURE DIVISION.
           INVOKE RSMBR6K "NEW" RETURNING O
           INVOKE O "M"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM RSMBR6.
