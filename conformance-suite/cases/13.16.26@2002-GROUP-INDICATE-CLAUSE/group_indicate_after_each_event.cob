      *>--- conformance-case
      *> id: group_indicate_after_each_event
      *> rules: [2002-FMT-13.16.26.1, 2002-GR-13.16.26.3-1,
      *>    2014-GR-13.18.28.3-1, GR-13.18.28.4-1]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.26.3 GR1: the item is present "only on the
      *> first occasion that a GENERATE is issued for the current
      *> detail group after" a) INITIATE, b) a page advance, c) any
      *> control break. The program reads the print file back and
      *> shows each line that is not blank; the characters that end
      *> a line or a page are dropped. Column 1 shows LINE-COUNTER,
      *> column 4 PAGE-COUNTER, column 6 the indicated item.
      *> The page has three lines. K is A four times and then B
      *> three times: lines 1 to 3 of page 1 (A on the first, event
      *> a), 1 to 3 of page 2 (A on the first, event b; B on the
      *> second, event c), and 1 of page 3 (B, event b).
      *> The detail E has occasions of its own: it is indicated on
      *> line 2 of page 3, though D was printed on that page before
      *> it, and not on line 3.
      *> Fails if the item is printed each time, if a page advance
      *> does not bring it back, or if the two details share one
      *> indication.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPIND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "GRPIND.TXT".
           SELECT CHK ASSIGN TO "GRPIND.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  K       PIC X     VALUE "A".
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 999   VALUE 0.
       01  WS-LINE PIC X(8) VALUE SPACES.
       REPORT SECTION.
       RD  R CONTROL IS K PAGE LIMIT IS 3 LINES.
       01  D TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC 99 SOURCE LINE-COUNTER.
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC X SOURCE K GROUP INDICATE.
       01  E TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC 99 SOURCE LINE-COUNTER.
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC X VALUE "E" GROUP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
       GENERATE D.
       GENERATE D.
       GENERATE D.
       GENERATE D.
       MOVE "B" TO K.
       GENERATE D.
       GENERATE D.
       GENERATE D.
       GENERATE E.
       GENERATE E.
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
                   IF WS-I NOT > 8
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
           END-EVALUATE.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
