      *>--- conformance-case
      *> id: control_footing_ends_at_the_footing_line
      *> rules: [GR-13.18.39.4-2, 2002-GR-13.16.37.3-2,
      *>    2014-GR-13.18.39.3-2, 2002-GR-13.16.55.3-8,
      *>    2014-GR-13.18.57.3-8, GR-13.18.57.4-8]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.39.4 GR2g: the FOOTING integer "defines the last
      *> line position on which any line of a control footing may be
      *> printed"; GR2f: LAST DETAIL is that of a detail. FIRST DETAIL
      *> is 2, LAST DETAIL 8, FOOTING 10. Each line shows PAGE-COUNTER
      *> and LINE-COUNTER after a GENERATE.
      *>   a detail on LINE 8                              1  8
      *>   the footing of K = 1 has two lines, 9 and 10:
      *>   past 8 and not past 10, so it stays; the detail
      *>   would be on 11: page 2                          2  2
      *>   a detail on LINE 8                              2  8
      *>   the footing of K = 2 has three lines, 9 to 11:
      *>   past 10, so page 3, lines 2 to 4; the detail    3  5
      *> §2014:13.18.39.3 GR2 and §2002:13.16.37.3 GR2 are the same.
      *> Fails if a control footing ends at LAST DETAIL, or runs past
      *> FOOTING.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGFOOT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PGFOOT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  K    PIC 9 VALUE 1.
       01  W-3  PIC X VALUE "N".
       01  W-PC PIC Z9.
       01  W-LC PIC Z9.
       REPORT SECTION.
       RD  R CONTROL IS K
           PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 8 FOOTING 10.
       01  D TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       01  D8 TYPE DETAIL LINE 8.
           03  COLUMN 1 PIC X VALUE "E".
       01  C-F TYPE CONTROL FOOTING K.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "F".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "G".
           03  LINE PLUS 1 PRESENT WHEN W-3 = "Y".
               05  COLUMN 1 PIC X VALUE "H".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE D8. PERFORM SHOW-P.
           MOVE 2 TO K.
           GENERATE D. PERFORM SHOW-P.
           GENERATE D8. PERFORM SHOW-P.
           MOVE "Y" TO W-3.
           MOVE 3 TO K.
           GENERATE D. PERFORM SHOW-P.
           TERMINATE R.
           CLOSE PRT.
           STOP RUN.
       SHOW-P.
           MOVE PAGE-COUNTER TO W-PC.
           MOVE LINE-COUNTER TO W-LC.
           DISPLAY W-PC " " W-LC.
