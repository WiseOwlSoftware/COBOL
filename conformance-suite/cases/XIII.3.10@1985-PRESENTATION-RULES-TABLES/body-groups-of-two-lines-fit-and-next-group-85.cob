      *>--- conformance-case
      *> id: body-groups-of-two-lines-fit-and-next-group-85
      *> rules: [1985-GR-XIII.3.10.8-3, 1985-GR-XIII.3.10.8-6]
      *> accept: [85]
      *> requires: [A.1-159, A.1-159-page, A.4.11]
      *> source-format: fixed
      *>---
      *> Body groups of two print lines, where the first line and the
      *> last one lead to different results.
      *> R-1: PAGE LIMIT 30 HEADING 1 FIRST DETAIL 5 LAST DETAIL 20
      *> FOOTING 25. LC = LINE-COUNTER after the GENERATE.
      *> G1, G2: relative by 1, lines 5 and 6; LC 6.
      *> G3: lines 5 and 8. §1985:XIII.3.10.8 GR3a: "If the value in
      *>   LINE-COUNTER is less than the integer of the first absolute
      *>   LINE NUMBER clause, then the body group shall be presented
      *>   on the page to which the report is currently positioned.":
      *>   6 is not less than 5, so page 2; LC 8. A test against the
      *>   last line, 8, would keep the group on page 1.
      *> G4: lines 9 and 12, NEXT GROUP 11: 8 < 9, page 2. GR6a "makes
      *>   a comparison of the line number on which the final print line
      *>   of the body group was presented and the integer of the NEXT
      *>   GROUP clause": 12 is not less than 11, so LC is the FOOTING
      *>   line, 25, and 11 is saved. A test of the first line, 9,
      *>   would give LC 11.
      *> G5: relative by 1: 25 + 1 is greater than 20, so page 3; LC is
      *>   the saved 11, and with no body group on the page yet the
      *>   line is the one behind it (GR4b); LC 12.
      *> R-2, no PAGE clause: G1 on the lines 1 and 1 + 2 = 3 with NEXT
      *>   GROUP PLUS 3. GR6f "places the sum of the line number on
      *>   which the final print line was presented and the NEXT GROUP
      *>   integer into LINE-COUNTER": LC 6; G2, relative by 1, on line
      *>   7. The first line would give LC 4 and line 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BODY2L85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-FF SYM-CR
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "body2l85.txt".
           SELECT CHK ASSIGN TO "body2l85.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R-1 R-2.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-PG   PIC 9     VALUE 1.
       01  WS-G    PIC 9     VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       01  WS-G-E  PIC Z9.
       01  WS-LC-E PIC Z9.
       01  WS-PG-E PIC X.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT 30 LINES HEADING 1 FIRST DETAIL 5
                LAST DETAIL 20 FOOTING 25.
       01  PH-1 TYPE PH LINE 1.
           02  COLUMN 1 PIC XX VALUE "PH".
           02  COLUMN 3 PIC 9 SOURCE PAGE-COUNTER.
       01  DE-R TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "R".
           02  COLUMN 2 PIC 9 SOURCE WS-G.
       01  DE-T TYPE DE.
           02  LINE 5.
               03  COLUMN 1 PIC X VALUE "T".
               03  COLUMN 2 PIC 9 SOURCE WS-G.
           02  LINE 8.
               03  COLUMN 1 PIC X VALUE "t".
               03  COLUMN 2 PIC 9 SOURCE WS-G.
       01  DE-N TYPE DE NEXT GROUP 11.
           02  LINE 9.
               03  COLUMN 1 PIC X VALUE "N".
               03  COLUMN 2 PIC 9 SOURCE WS-G.
           02  LINE 12.
               03  COLUMN 1 PIC X VALUE "n".
               03  COLUMN 2 PIC 9 SOURCE WS-G.
       RD  R-2.
       01  DE-U TYPE DE NEXT GROUP PLUS 3.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "U".
               03  COLUMN 2 PIC 9 SOURCE WS-G.
           02  LINE PLUS 2.
               03  COLUMN 1 PIC X VALUE "u".
               03  COLUMN 2 PIC 9 SOURCE WS-G.
       01  DE-V TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "V".
           02  COLUMN 2 PIC 9 SOURCE WS-G.
       PROCEDURE DIVISION.
       MAIN-1.
           DISPLAY "==== R-1".
           OPEN OUTPUT PRT.
           INITIATE R-1.
           ADD 1 TO WS-G.
           GENERATE DE-R.
           PERFORM SHOW-LC-1.
           ADD 1 TO WS-G.
           GENERATE DE-R.
           PERFORM SHOW-LC-1.
           ADD 1 TO WS-G.
           GENERATE DE-T.
           PERFORM SHOW-LC-1.
           ADD 1 TO WS-G.
           GENERATE DE-N.
           PERFORM SHOW-LC-1.
           ADD 1 TO WS-G.
           GENERATE DE-R.
           PERFORM SHOW-LC-1.
           TERMINATE R-1.
           CLOSE PRT.
           PERFORM READ-BACK.
           DISPLAY "==== R-2".
           MOVE 0 TO WS-G.
           OPEN OUTPUT PRT.
           INITIATE R-2.
           ADD 1 TO WS-G.
           GENERATE DE-U.
           PERFORM SHOW-LC-2.
           ADD 1 TO WS-G.
           GENERATE DE-V.
           PERFORM SHOW-LC-2.
           TERMINATE R-2.
           CLOSE PRT.
           PERFORM READ-BACK.
           STOP RUN.
       SHOW-LC-1.
           MOVE LINE-COUNTER OF R-1 TO WS-LC-E.
           MOVE WS-G TO WS-G-E.
           DISPLAY "G" WS-G-E " LINE-COUNTER " WS-LC-E.
       SHOW-LC-2.
           MOVE LINE-COUNTER OF R-2 TO WS-LC-E.
           MOVE WS-G TO WS-G-E.
           DISPLAY "G" WS-G-E " LINE-COUNTER " WS-LC-E.
       READ-BACK.
           MOVE "N" TO WS-EOF.
           MOVE 0 TO WS-LN.
           MOVE 0 TO WS-I.
           MOVE 1 TO WS-PG.
           MOVE SPACES TO WS-LINE.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC = SYM-FF
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   ADD 1 TO WS-PG
                   MOVE 0 TO WS-LN
               ELSE
                   IF CHK-REC NOT = SYM-CR
                       ADD 1 TO WS-I
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               MOVE WS-PG TO WS-PG-E
               MOVE WS-LN TO WS-LN-E
               DISPLAY "PAGE " WS-PG-E " LINE " WS-LN-E " ["
                   WS-LINE(1:4)
                   "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
