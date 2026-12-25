      *>--- conformance-case
      *> id: pb7031_linage_data_names_next_page_85
      *> rules: [1985-GR-VII.3.7.4-3, 1985-GR-VII.3.7.4-6,
      *>    1985-GR-VII.3.7.4-7, 1985-GR-VII.3.7.4-8,
      *>    1985-FMT-VII.3.2.2, 1985-GR-VII.3.7.4-9,
      *>    1985-GR-VII.4.7.4-18, 1985-GR-VII.3.7.4-2]
      *> accept: [85]
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.7.4 GR3, GR6, GR7, GR8 (THE LINAGE CLAUSE). The
      *> page body and the footing line come from data items LN-B and
      *> LN-F: 5 and 4 when OPEN OUTPUT runs. GR7a and GR8 use the item
      *> values at OPEN for the first page, so changing them in the
      *> middle of page 1 changes nothing there; GR7b and GR8 use the
      *> values at "the time a WRITE statement with the ADVANCING PAGE
      *> phrase is executed or a page overflow condition occurs" for the
      *> next page. GR3: the footing area runs from the footing line to
      *> the end of the body, so a write whose LINAGE-COUNTER reaches
      *> the footing line or beyond ends the page's footing: the
      *> END-OF-PAGE imperative runs (§1985:VII.4.7.4 GR18).
      *> LINAGE-COUNTER is 1 after OPEN OUTPUT (GR9d), AFTER ADVANCING 1 LINE
      *> adds 1 (GR9c.2), a write that would pass the body is a page
      *> overflow and the record goes to line 1 of the next page.
      *> Page 1 (body 5, footing 4) after LN-B=3 and LN-F=2 are set
      *> following write 1. Write 2 is at line 3: before the footing 4
      *> of the OPEN, in the footing area if LN-F were read at the WRITE:
      *>   W1 counter 2 (not footing)   W2 counter 3 (not footing)
      *>   W3 counter 4 (footing 4: EOP) W4 counter 5 (EOP)
      *>   W5 would be 6 > 5: overflow, counter 1, EOP runs.
      *> Page 2 (body 3, footing 2 from the new item values):
      *>   W6 counter 2 (EOP) W7 counter 3 (EOP)
      *>   W8 would be 4 > 3: overflow, counter 1, EOP runs.
      *> Then LN-B=4 and LN-F=3, and WRITE AFTER ADVANCING PAGE (W9)
      *> resets the counter to 1 (GR9c.1) and starts page 3 (body 4,
      *> footing 3):
      *>   W10 counter 2 (not footing) W11 counter 3 (EOP)
      *>   W12 counter 4 (EOP) W13 would be 5 > 4: overflow, counter 1.
      *> At 85 alone: from 2002 on a page overflow is there when the
      *> counter "is equal to or exceeds" the page size, and the
      *> LINAGE-COUNTER of W4, W7 and W12 shown here is at the page
      *> size.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P-FILE ASSIGN TO "pb7031c.prt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  P-FILE
           LINAGE IS LN-B LINES
               WITH FOOTING AT LN-F
               LINES AT TOP LN-T
               LINES AT BOTTOM LN-M.
       01  P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  LN-B PIC 9 VALUE 5.
       01  LN-F PIC 9 VALUE 4.
       01  LN-T PIC 9 VALUE 0.
       01  LN-M PIC 9 VALUE 0.
       01  WS-N PIC 99 VALUE ZERO.
       01  WS-N-E PIC Z9.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT P-FILE.
           PERFORM LINE-OUT 1 TIMES.
           MOVE 3 TO LN-B.
           MOVE 2 TO LN-F.
           PERFORM LINE-OUT 7 TIMES.
           MOVE 4 TO LN-B.
           MOVE 3 TO LN-F.
           ADD 1 TO WS-N.
           MOVE "PAGE" TO P-REC.
           WRITE P-REC AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER OF P-FILE TO WS-LC.
           MOVE WS-N TO WS-N-E.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "W " WS-N-E " PAGE     LC " WS-LC-E.
           PERFORM LINE-OUT 4 TIMES.
           CLOSE P-FILE.
           STOP RUN.
       LINE-OUT.
           ADD 1 TO WS-N.
           MOVE "LINE" TO P-REC.
           WRITE P-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF P-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "W " WS-N-E " EOP      LC " WS-LC-E
               NOT AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF P-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "W " WS-N-E " NOT EOP  LC " WS-LC-E
           END-WRITE.
