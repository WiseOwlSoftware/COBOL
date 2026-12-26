      *>--- conformance-case
      *> id: group_indicate_page_without_control_85
      *> rules: [1985-GR-XIII.3.13.4-2, 1985-GR-XIII.3.13.4-1]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.13.4 GR2 gives one presentation for an INITIATE
      *> only where the report "specifies neither a PAGE clause nor a
      *> CONTROL clause". This report has a PAGE clause and no CONTROL
      *> clause, so GR1 b applies: the item is presented "On the first
      *> presentation of the detail report group after every page
      *> advance".
      *> DERIVATION. The page has three lines, all for body groups.
      *> Details 1 to 3 fill page 1; the fourth does not fit, so it
      *> follows a page advance: AA stands at 1 and 4, spaces at 2, 3
      *> and 5.
      *> Fails if the item is presented once whenever the CONTROL
      *> clause is missing (no AA at 4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1022I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M1022I.TXT".
           SELECT CHK ASSIGN TO "M1022I.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  N       PIC 9     VALUE 0.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 3 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "AA" GROUP INDICATE.
           02  COLUMN 4 PIC 9 SOURCE N.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           MOVE 1 TO N.
           GENERATE D1.
           MOVE 2 TO N.
           GENERATE D1.
           MOVE 3 TO N.
           GENERATE D1.
           MOVE 4 TO N.
           GENERATE D1.
           MOVE 5 TO N.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT.
           PERFORM READ-BACK.
           STOP RUN.
       READ-BACK.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF OR CHK-REC = SYM-FF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-CR
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:4) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
