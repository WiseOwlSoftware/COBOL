      *>--- conformance-case
      *> id: suite23_linage_logical_page_sizes
      *> rules: [GR-13.18.34.4-1, GR-13.18.34.4-5, GR-13.18.34.4-8,
      *>    2014-GR-13.18.34.3-1, 2002-GR-13.16.32.3-1,
      *>    2002-GR-13.16.32.3-6, 2014-GR-13.18.34.3-8,
      *>    2002-GR-13.16.32.3-5, 2014-GR-13.18.34.3-5,
      *>    2014-FMT-13.18.34.1, 2002-FMT-13.16.32.1]
      *> accept: {from: 2002}
      *> requires: [A.3-37, A.3-37-line, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.34.4 GR1: the logical page size is the sum of the
      *> page size and the two margins, a margin not specified being
      *> zero; GR5: LINES AT BOTTOM is the number of lines in the
      *> bottom margin; GR8: "Each logical page is contiguous to the
      *> next with no additional spacing provided."
      *> Each file has a page of three lines. A is written one line
      *> after the first, on line 2 of the page; B two lines after it
      *> would be on line 4, a page overflow, so it goes to line 1 of
      *> the next page; C is on line 2 of that page. In lines of the
      *> file, T being the top margin and S the logical page size:
      *> A = T + 2, B = S + T + 1, C = S + T + 2.
      *>   P1 no margins      S 3        2  4  5
      *>   P2 TOP 3           S 6        5 10 11
      *>   P3 BOTTOM 2        S 5        2  6  7
      *>   P4 TOP 3, BOTTOM 2 S 8        5 12 13
      *>   P5 as P4, and FOOTING 2: the sum leaves the FOOTING phrase
      *>      out, so S is 8 and the lines are those of P4. With the 2
      *>      counted S would be 10, and B and C on 14 and 15.
      *> GR1 also: with no FOOTING phrase the only end-of-page
      *> condition is the page overflow, so of A, B and C B alone has it.
      *> D goes to line 3 of P1, the last of the page. §2023:14.9.51.4
      *> GR26 leaves open whether that is an overflow (its item a) says
      *> "equal to or exceeds the page size", its first sentence "do not
      *> fit"), but an overflow resets LINAGE-COUNTER to 1. So an
      *> end-of-page of D with LINAGE-COUNTER at 3 would be one
      *> "independent of the page overflow condition".
      *> The files are read back one character at a time and the line
      *> feeds before each letter are counted.
      *> Fails if a margin that is not written is not zero, a margin
      *> is not part of the page, a line is added between two pages,
      *> or an end-of-page is reported without an overflow: a compiler
      *> that takes the page size as the footing start displays
      *> FOOTING ON THE LAST LINE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23LPAG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A ARE 11.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "s23lpag1.prt".
           SELECT P2 ASSIGN TO "s23lpag2.prt".
           SELECT P3 ASSIGN TO "s23lpag3.prt".
           SELECT P4 ASSIGN TO "s23lpag4.prt".
           SELECT P5 ASSIGN TO "s23lpag5.prt".
           SELECT CHK ASSIGN USING W-NAME.
       DATA DIVISION.
       FILE SECTION.
       FD  P1 LINAGE IS 3 LINES.
       01  R1 PIC X.
       FD  P2 LINAGE IS 3 LINES LINES AT TOP 3.
       01  R2 PIC X.
       FD  P3 LINAGE IS 3 LINES LINES AT BOTTOM 2.
       01  R3 PIC X.
       FD  P4 LINAGE IS 3 LINES LINES AT TOP 3 LINES AT BOTTOM 2.
       01  R4 PIC X.
       FD  P5 LINAGE IS 3 LINES WITH FOOTING AT 2
           LINES AT TOP 3 LINES AT BOTTOM 2.
       01  R5 PIC X.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-NAME PIC X(12).
       01  W-EOF  PIC X.
       01  W-LINE PIC 99.
       01  W-EOP  PIC X(3).
       01  W-D    PIC X VALUE "N".
       01  W-SHOW.
           05  W-AT PIC ZZ9 OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT P1 P2 P3 P4 P5.
           MOVE SPACES TO W-EOP.
           MOVE "A" TO R1.
           WRITE R1 AFTER ADVANCING 1 LINE
               AT END-OF-PAGE MOVE "A" TO W-EOP (1:1).
           MOVE "B" TO R1.
           WRITE R1 AFTER ADVANCING 2 LINES
               AT END-OF-PAGE MOVE "B" TO W-EOP (2:1).
           MOVE "C" TO R1.
           WRITE R1 AFTER ADVANCING 1 LINE
               AT END-OF-PAGE MOVE "C" TO W-EOP (3:1).
           DISPLAY "END-OF-PAGE [" W-EOP "]".
           MOVE "D" TO R1.
           WRITE R1 AFTER ADVANCING 1 LINE
               AT END-OF-PAGE MOVE "Y" TO W-D.
           IF W-D = "Y" AND LINAGE-COUNTER OF P1 = 3
               DISPLAY "FOOTING ON THE LAST LINE"
           ELSE
               DISPLAY "NO FOOTING ON THE LAST LINE".
           MOVE "A" TO R2 R3 R4 R5.
           WRITE R2 AFTER ADVANCING 1 LINE.
           WRITE R3 AFTER ADVANCING 1 LINE.
           WRITE R4 AFTER ADVANCING 1 LINE.
           WRITE R5 AFTER ADVANCING 1 LINE.
           MOVE "B" TO R2 R3 R4 R5.
           WRITE R2 AFTER ADVANCING 2 LINES.
           WRITE R3 AFTER ADVANCING 2 LINES.
           WRITE R4 AFTER ADVANCING 2 LINES.
           WRITE R5 AFTER ADVANCING 2 LINES.
           MOVE "C" TO R2 R3 R4 R5.
           WRITE R2 AFTER ADVANCING 1 LINE.
           WRITE R3 AFTER ADVANCING 1 LINE.
           WRITE R4 AFTER ADVANCING 1 LINE.
           WRITE R5 AFTER ADVANCING 1 LINE.
           CLOSE P1 P2 P3 P4 P5.
           MOVE "s23lpag1.prt" TO W-NAME.
           PERFORM READ-BACK.
           DISPLAY "NO MARGINS" W-SHOW.
           MOVE "s23lpag2.prt" TO W-NAME.
           PERFORM READ-BACK.
           DISPLAY "TOP 3     " W-SHOW.
           MOVE "s23lpag3.prt" TO W-NAME.
           PERFORM READ-BACK.
           DISPLAY "BOTTOM 2  " W-SHOW.
           MOVE "s23lpag4.prt" TO W-NAME.
           PERFORM READ-BACK.
           DISPLAY "BOTH      " W-SHOW.
           MOVE "s23lpag5.prt" TO W-NAME.
           PERFORM READ-BACK.
           DISPLAY "FOOTING 2 " W-SHOW.
           STOP RUN.
       READ-BACK.
           MOVE SPACES TO W-SHOW.
           MOVE 1 TO W-LINE.
           MOVE "N" TO W-EOF.
           OPEN INPUT CHK.
           PERFORM UNTIL W-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO W-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
       TAKE-BYTE.
           EVALUATE CHK-REC
               WHEN SYM-X0A ADD 1 TO W-LINE
               WHEN "A" MOVE W-LINE TO W-AT (1)
               WHEN "B" MOVE W-LINE TO W-AT (2)
               WHEN "C" MOVE W-LINE TO W-AT (3)
           END-EVALUATE.
