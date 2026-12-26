      *>--- conformance-case
      *> id: linage-margins-are-read-again-for-the-next-page
      *> rules: [2002-GR-13.16.32.3-6, 2014-GR-13.18.34.3-6,
      *>    GR-13.18.34.4-6, GR-14.9.51.4-25, 2002-GR-14.8.47.3-22, 2014-GR-14.9.47.3-23, GR-14.9.51.4-26,
      *>    2014-GR-14.9.47.3-22, 2002-GR-14.8.47.3-21]
      *> accept: {from: 2002}
      *> requires: [A.3-37, A.3-37-line, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.32.3 GR6b (§2014:13.18.34.3 GR6b, §2023:13.18.34.4
      *> GR6b): the value of a data-name of the LINAGE clause is taken
      *> at the completion of OPEN OUTPUT, during a WRITE with ADVANCING
      *> PAGE and during a WRITE that causes a page overflow, and "the
      *> value applies to the next logical page".
      *> The page size is 3. The margins are data items, 1 and 1 at the
      *> OPEN, so page 1 has 5 lines. A is written one line after the
      *> first line of its body, on line 3 of the file. The margins
      *> become 3 and 2, and B is written AFTER ADVANCING PAGE: page 1
      *> keeps its bottom margin of 1, page 2 begins at line 6 and its
      *> body at line 9. The margins become 2 and 0, and C, three lines
      *> after B, overflows page 2, which has 8 lines: page 3 begins at
      *> line 14 and its body at line 16.
      *> The file is read back one character at a time and the line
      *> feeds before each letter are counted. A compiler that keeps the
      *> values of the OPEN has B at 7 and C at 12, and one that takes a
      *> new bottom margin for the current page has B at 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNMARG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A ARE 11.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "lnmarg.prt".
           SELECT CHK ASSIGN TO "lnmarg.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  P LINAGE IS 3 LINES
           LINES AT TOP W-T LINES AT BOTTOM W-B.
       01  R PIC X.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-T    PIC 9 VALUE 1.
       01  W-B    PIC 9 VALUE 1.
       01  W-EOF  PIC X VALUE "N".
       01  W-LINE PIC 99 VALUE 1.
       01  W-E    PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT P.
           MOVE "A" TO R.
           WRITE R AFTER ADVANCING 1 LINE.
           MOVE 3 TO W-T.
           MOVE 2 TO W-B.
           MOVE "B" TO R.
           WRITE R AFTER ADVANCING PAGE.
           MOVE 2 TO W-T.
           MOVE 0 TO W-B.
           MOVE "C" TO R.
           WRITE R AFTER ADVANCING 3 LINES.
           CLOSE P.
           OPEN INPUT CHK.
           PERFORM UNTIL W-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO W-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               ADD 1 TO W-LINE
           ELSE
               IF CHK-REC = "A" OR "B" OR "C"
                   MOVE W-LINE TO W-E
                   DISPLAY CHK-REC " LINE " W-E
               END-IF
           END-IF.
