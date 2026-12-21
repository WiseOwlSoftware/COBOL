      *>--- conformance-case
      *> id: pb7601_resume_control_footing_restores
      *> rules: [2002-GR-14.8.31.3-2, 2002-GR-13.16.15.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> Determination D-RESUME-BEFORE-REPORTING (docs/conformance/3,
      *> kb/Work PB7601): a RESUME in a control footing's USE BEFORE
      *> REPORTING declarative ends the GENERATE (§2002:14.8.31.3 GR2),
      *> and the control data items the break swapped for their priors
      *> get the program's values back. During the break the footing
      *> sees the prior: "the current contents of control data items
      *> are saved and the corresponding prior controls are stored in
      *> the control data items":
      *>   cite.py: OK  §2002:13.16.15.3 GR4a
      *> so the declarative sees WS-KEY = 1. The standard says nothing
      *> of a break the RESUME abandons; WiseOwl COBOL restores the
      *> saved value, so after the GENERATE WS-KEY is 2 again, and
      *> neither CF-1 nor the detail is printed (LINE-COUNTER 01, the
      *> first detail's line). Fails if the abandoned break leaves the
      *> prior (1) in WS-KEY, or if the GENERATE goes on (LC 03).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSMBR4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rsmbr4.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT
           REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-KEY  PIC 9 VALUE 1.
       01 L2      PIC 99.
       REPORT SECTION.
       RD R-1 PAGE LIMIT IS 20 LINES CONTROL IS WS-KEY.
       01 DET-1 TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC 9 SOURCE IS WS-KEY.
       01 CF-1 TYPE CF WS-KEY LINE PLUS 1.
           03 COLUMN 1 PIC X(2) VALUE "CF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR-CF SECTION. USE BEFORE REPORTING CF-1.
       BR-CF-P.
           DISPLAY "CF DECLARATIVE SEES " WS-KEY
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           MOVE 2 TO WS-KEY.
           GENERATE DET-1.
           MOVE LINE-COUNTER TO L2.
           DISPLAY "AFTER GENERATE KEY " WS-KEY " LC " L2.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
