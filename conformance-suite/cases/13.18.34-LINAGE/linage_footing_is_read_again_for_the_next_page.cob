      *>--- conformance-case
      *> id: linage_footing_is_read_again_for_the_next_page
      *> rules: [2002-GR-13.16.32.3-6, 2014-GR-13.18.34.3-6,
      *>    GR-13.18.34.4-6]
      *> accept: {from: 2002}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.32.3 GR6 b (§2014:13.18.34.3 and §2023:13.18.34.4
      *> the same): the footing start is the content of the data item
      *> at the completion of OPEN OUTPUT, during a WRITE with
      *> ADVANCING PAGE and during a WRITE that causes a page overflow,
      *> and "the value applies to the next logical page". Page 1 has
      *> the footing 3 of the OPEN although the item is 5 afterwards:
      *> line 2 no end of page, lines 3 and 4 end of page. ADVANCING
      *> PAGE reads 5: lines 2, 3 and 4 of page 2 give none. The item
      *> is 2 when three lines after line 4 pass the page size of 5:
      *> line 2 of page 3 is an end of page. Fails if the footing of
      *> the OPEN is kept (page 2: EOP at line 3), or if the item is
      *> read at each WRITE (page 1: no EOP).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16LFT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "A16LFT.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  P LINAGE IS 5 LINES WITH FOOTING AT W-F.
       01  R PIC X.
       WORKING-STORAGE SECTION.
       01  W-F PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT P
           MOVE 5 TO W-F
           DISPLAY "PAGE 1"
           PERFORM PUT-P 3 TIMES
           DISPLAY "PAGE 2"
           MOVE "B" TO R
           WRITE R AFTER ADVANCING PAGE
           PERFORM PUT-P 3 TIMES
           MOVE 2 TO W-F
           MOVE "C" TO R
           WRITE R AFTER ADVANCING 3 LINES
           DISPLAY "PAGE 3"
           PERFORM PUT-P
           CLOSE P
           STOP RUN.
       PUT-P.
           MOVE "A" TO R
           WRITE R AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "EOP"
               NOT AT END-OF-PAGE DISPLAY "NO EOP"
           END-WRITE.
