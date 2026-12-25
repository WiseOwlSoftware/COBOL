      *>--- conformance-case
      *> id: present_when_items_lines_and_groups
      *> rules: [2002-GR-13.16.39.3-2, 2002-SR-13.16.14.2-7,
      *>    2002-SR-13.16.14.2-8, 2002-SR-13.13.2-16,
      *>    2002-SR-13.16.33.2-6, 2002-GR-13.16.52.3-10,
      *>    GR-13.18.41.4-2, 2014-GR-13.18.41.3-2, GR-13.18.41.4-3,
      *>    2014-GR-13.18.41.3-3, GR-13.18.54.4-10, 2002-GR-13.16.39.3-3,
      *>    SR-13.18.14.3-7, SR-13.18.14.3-8]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.39.3 GR2: an entry whose condition-1 is false
      *> is treated "as though the entry were omitted from the
      *> description of the report group". The program reads the
      *> print file back and shows each line that is not blank; the
      *> characters that end a line or a page are dropped. Columns
      *> 30-31 show LINE-COUNTER.
      *> D1 is printed for K = 1, 2 and 3. ONE and MANY stand at
      *> the same columns and TWO before them, each under its own
      *> condition (§2002:13.16.14.2 SR7, SR8a). The second line is
      *> present only for K = 2: for 1 and 3 it takes no line, and
      *> SUB, whose own condition is true, is absent with it
      *> (GR2b). Z is therefore on lines 2, 5 and 7.
      *> D2 is a level-01 entry with K = 3: generated with K = 1 it
      *> prints nothing and leaves LINE-COUNTER at 2; with K = 3
      *> WHOLE is on line 8. D3 has line 22 before line 20, each
      *> under its own condition (§2002:13.16.33.2 SR6a): line 20
      *> for K = 3.
      *> The control footing's sum is absent at the first break of
      *> C and "is not reset to zero" (§2002:13.16.52.3 GR10): 1 +
      *> 2 is kept, and the second break prints it with 4: 07. The
      *> two footings are on lines 23 and 25.
      *> Fails if an absent line leaves a blank one, if an item
      *> under an absent group is printed, or if the suppressed sum
      *> is reset.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRSWHN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PRSWHN.TXT".
           SELECT CHK ASSIGN TO "PRSWHN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  K       PIC 9     VALUE 1.
       01  C       PIC 9     VALUE 1.
       01  W-V     PIC 9     VALUE 0.
       01  W-SHOW  PIC 9     VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 999   VALUE 0.
       01  WS-LINE PIC X(32) VALUE SPACES.
       REPORT SECTION.
       RD  R CONTROL IS C PAGE LIMIT IS 60 LINES.
       01  D1 TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 10 PIC X(3) VALUE "ONE"
                   PRESENT WHEN K = 1.
               05  COLUMN 5 PIC X(3) VALUE "TWO"
                   PRESENT WHEN K = 2.
               05  COLUMN 10 PIC X(4) VALUE "MANY"
                   PRESENT WHEN K > 2.
               05  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
           03  LINE PLUS 1 PRESENT WHEN K = 2.
               05  COLUMN 1 PIC X(5) VALUE "GROUP".
               05  COLUMN 7 PIC X(3) VALUE "SUB"
                   PRESENT WHEN K < 9.
               05  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "Z".
               05  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
       01  D2 TYPE DETAIL PRESENT WHEN K = 3.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(5) VALUE "WHOLE".
               05  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
       01  D3 TYPE DETAIL.
           03  LINE 22 PRESENT WHEN K = 1.
               05  COLUMN 1 PIC X(3) VALUE "L22".
               05  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
           03  LINE 20 PRESENT WHEN K = 3.
               05  COLUMN 1 PIC X(3) VALUE "L20".
               05  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
       01  D4 TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC 9 SOURCE W-V.
               05  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
       01  CF1 TYPE CONTROL FOOTING C.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(3) VALUE "SUM".
               05  COLUMN 5 PIC 99 SUM W-V PRESENT WHEN W-SHOW = 1.
               05  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
       GENERATE D1.
       GENERATE D2.
       MOVE 2 TO K.
       GENERATE D1.
       MOVE 3 TO K.
       GENERATE D1.
       GENERATE D2.
       GENERATE D3.
       MOVE 1 TO W-V.
       GENERATE D4.
       MOVE 2 TO W-V.
       GENERATE D4.
       MOVE 2 TO C.
       MOVE 4 TO W-V.
       GENERATE D4.
       MOVE 1 TO W-SHOW.
           TERMINATE R.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           STOP RUN.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN CHK-REC = SYM-X0A OR SYM-X0C OR SYM-X0D
                   PERFORM SHOW-LINE
               WHEN OTHER
                   ADD 1 TO WS-I
                   IF WS-I NOT > 32
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
           END-EVALUATE.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
