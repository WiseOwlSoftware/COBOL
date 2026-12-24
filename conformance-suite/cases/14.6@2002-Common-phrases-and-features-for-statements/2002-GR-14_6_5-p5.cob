      *>--- conformance-case
      *> id: 2002-GR-14_6_5-p5
      *> rules: [2002-GR-14.6.5-p5, 2014-GR-14.7.5-p5]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.6.5 p5: "For the arithmetic statements with the
      *> CORRESPONDING phrase, if the SIZE ERROR phrase is not
      *> specified and any of the implied statements raises a size
      *> error condition, the level-3 EC-SIZE exception condition for
      *> the last of the implied statements that raised a size error
      *> condition is set to exist after all of the implied statements
      *> are completed." The second of the three implied additions, 5
      *> to 7 in a PIC 9 item, raises the size error condition. The USE
      *> procedure for EC-SIZE displays the results of the first and
      *> the third: 1 to 3 is 4, and 2 to 4 is 6. What the item of the
      *> second holds is not fixed when the SIZE ERROR phrase is
      *> absent, and is not displayed.
      *> A compiler that raises the exception condition at the second
      *> addition displays 4 for the third result, which that addition
      *> has not reached. One that raises none displays NO EXCEPTION.
       >>TURN EC-SIZE CHECKING ON
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CORRSZ.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 SRC.
000600    05 A PIC 9 VALUE 1.
000700    05 B PIC 9 VALUE 5.
000800    05 C PIC 9 VALUE 2.
000900 01 DST.
001000    05 A PIC 9 VALUE 3.
001100    05 B PIC 9 VALUE 7.
001200    05 C PIC 9 VALUE 4.
001250 01 ED PIC Z9.
001300 PROCEDURE DIVISION.
001400 DECLARATIVES.
001500 SZ SECTION.
001600     USE AFTER EXCEPTION CONDITION EC-SIZE.
001700 SZ-1.
001800     MOVE A OF DST TO ED.
001810     DISPLAY "A=" ED.
001900     MOVE C OF DST TO ED.
001910     DISPLAY "C=" ED.
002000     STOP RUN.
002100 END DECLARATIVES.
002200 MAIN SECTION.
002300 M-1.
002400     ADD CORRESPONDING SRC TO DST.
002500     DISPLAY "NO EXCEPTION".
002600     STOP RUN.
