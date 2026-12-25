      *>--- conformance-case
      *> id: pb7028_top_margin_linage_85
      *> rules: [1985-GR-III.2-p317]
      *> accept: [85]
      *> requires: [A.3-37, A.3-37-line]
      *> source-format: fixed
      *> output-file: {name: pb7028top.txt, expected: pb7028_top_margin_linage_85.exp}
      *>---
      *> kb/Work PB7028: §1985:III.2 p317 (cite.py: OK): "Top Margin.
      *> An empty area which precedes the page body." The page body is
      *> "That part of the logical page in which lines can be written
      *> and/or spaced" (§1985:III.2 p209, cite.py: OK; GR2 of §1985:VII.3.7.4 names
      *> it the page body, cite.py: OK), and the LINES AT TOP
      *> phrase gives the number of lines of the top margin
      *> (§1985:VII.3.7.4 GR4, cite.py: OK: "specifies the number of
      *> lines that comprise the top margin on the logical page"). The
      *> value of LINAGE-COUNTER "represents the line number at which
      *> the device is positioned within the current page body"
      *> (§1985:VII.3.7.4 GR9, cite.py: OK).
      *> The file LF has LINAGE IS 3 LINES WITH FOOTING AT 3 LINES AT
      *> TOP 2: a page body of three lines preceded by a top margin of
      *> two empty lines. The program opens LF for output and writes
      *> two records, showing LINAGE-COUNTER at each step.
      *> Derivation: OPEN OUTPUT sets LINAGE-COUNTER to one
      *> (§1985:VII.3.7.4 GR9d), so the counter is 1 although two
      *> margin lines precede the body: A shows 1. A WRITE with
      *> ADVANCING 1 LINE increments it by one (GR9c2): after the
      *> first record 2 (B), after the second 3 (C), a value that
      *> stays within the page body of 3 lines. The top margin is
      *> empty, so the file's first record, R1, is preceded by exactly
      *> the two empty lines of the margin and R2 follows R1.
      *> How it can fail: a compiler that counts the top margin into
      *> the page body (the counter then starts at 3 or the page
      *> overflows early) or leaves out the empty lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028TOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF ASSIGN TO "pb7028top.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  LF LINAGE IS 3 LINES WITH FOOTING AT 3
               LINES AT TOP 2.
       01  LF-REC PIC X(2).
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 9.
       01  WS-LC-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LF.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "A " WS-LC-E.
           MOVE "R1" TO LF-REC.
           WRITE LF-REC BEFORE ADVANCING 1 LINE.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "B " WS-LC-E.
           MOVE "R2" TO LF-REC.
           WRITE LF-REC BEFORE ADVANCING 1 LINE.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "C " WS-LC-E.
           CLOSE LF.
           STOP RUN.
