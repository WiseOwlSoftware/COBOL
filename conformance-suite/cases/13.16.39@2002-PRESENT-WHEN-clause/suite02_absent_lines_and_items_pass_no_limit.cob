      *>--- conformance-case
      *> id: suite02_absent_lines_and_items_pass_no_limit
      *> rules: [2002-GR-13.16.39.3-3, 2014-GR-13.18.41.3-3,
      *>    GR-13.18.41.4-3]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.39.3 GR3b: absolute lines of absent items do
      *> not overlap, here the two lines 2. GR3c: trailing relative
      *> lines of absent items do not make the group pass its lower
      *> limit, here line 5, which only one of the two lines after
      *> line 4 may reach. GR3f: trailing relative printable items
      *> that are absent do not make the line pass the page width,
      *> here column 10, which only one of the two items after
      *> column 7 may reach. The third item is present and stands
      *> in columns 8 to 10. A compiler that counts what is absent
      *> raises one of the three conditions, refuses the program,
      *> or prints CCC in columns 11 to 13.
       >>TURN EC-REPORT-LINE-OVERLAP CHECKING ON
       >>TURN EC-REPORT-PAGE-LIMIT CHECKING ON
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02ALI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S02ALIR".
           SELECT CHK ASSIGN TO "S02ALIR".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-A PIC 9 VALUE 2.
       01  W-LC PIC Z9.
       01  W-END PIC X VALUE "N".
       01  W-I PIC 99 VALUE 0.
       01  W-LINE PIC X(12) VALUE SPACES.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 5 LINES 10 COLUMNS.
       01  D1 TYPE DETAIL.
           03  LINE 2 PRESENT WHEN W-A = 1.
               05  COLUMN 1 PIC X(3) VALUE "ONE".
           03  LINE 2 PRESENT WHEN W-A = 2.
               05  COLUMN 1 PIC X(3) VALUE "TWO".
           03  LINE 4.
               05  COLUMN 5 PIC X(3) VALUE "AAA".
               05  COLUMN PLUS 1 PIC X(3) VALUE "BBB"
                   PRESENT WHEN W-A = 1.
               05  COLUMN PLUS 1 PIC X(3) VALUE "CCC"
                   PRESENT WHEN W-A = 2.
           03  LINE PLUS 1 PRESENT WHEN W-A = 1.
               05  COLUMN 1 PIC X VALUE "P".
           03  LINE PLUS 1 PRESENT WHEN W-A = 2.
               05  COLUMN 1 PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           MOVE LINE-COUNTER TO W-LC
           DISPLAY "LINE " W-LC
           TERMINATE R1
           CLOSE PRT
           OPEN INPUT CHK
           PERFORM UNTIL W-END = "Y"
               READ CHK
                   AT END MOVE "Y" TO W-END
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM
           CLOSE CHK
           PERFORM SHOW-LINE
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = X"0A" OR CHK-REC = X"0C"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO W-I
                   MOVE CHK-REC TO W-LINE (W-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF W-LINE NOT = SPACES
               DISPLAY "[" W-LINE "]"
           END-IF
           MOVE SPACES TO W-LINE
           MOVE 0 TO W-I.
