      *>--- conformance-case
      *> id: write_before_after_line_counter
      *> rules: [GR-14.9.51.4-25, 2014-GR-14.9.47.3-22,
      *>    2014-DOC-A.3-31, 2014-FMT-14.9.47.1, FMT-14.9.51.2, 2002-GR-14.8.47.3-21,
      *>    SR-14.9.51.3-17]
      *> accept: {from: 2002}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> BEFORE ADVANCING and AFTER ADVANCING each move the page by the
      *> lines the phrase names, wherever the line itself is presented
      *> (§2023:14.9.51.4 GR25 a), b) and g)); the page's position is
      *> LINAGE-COUNTER's value (§2023:13.18.34.4 GR7).
      *> The bytes of the print file are the implementor's and the test
      *> does not read them.
      *> DERIVATION, LINAGE 5: OPEN OUTPUT sets the counter to 1.
      *>   AFTER 1        2        BEFORE 1       3
      *>   no ADVANCING   4 (as if AFTER ADVANCING 1 LINE)
      *>   BEFORE 0       4 (no repositioning)
      *>   AFTER ZN, 0    4 (the same by identifier-2)
      *>   BEFORE PAGE    1 (the first line of the next logical page)
      *>   BEFORE 2       3
      *>   AFTER PAGE     1
      *> A compiler that lets BEFORE after AFTER advance nothing, or
      *> twice, shows another number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRBALC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PL ASSIGN TO "wrbalc.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD PL LINAGE IS 5 LINES.
       01 PL-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 ZN       PIC 9 VALUE 0.
       01 LC-E     PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PL.
           MOVE "AAA" TO PL-REC.
           PERFORM SHOW-COUNTER.
           WRITE PL-REC AFTER ADVANCING 1 LINE.
           PERFORM SHOW-COUNTER.
           WRITE PL-REC BEFORE ADVANCING 1 LINE.
           PERFORM SHOW-COUNTER.
           WRITE PL-REC.
           PERFORM SHOW-COUNTER.
           WRITE PL-REC BEFORE ADVANCING 0 LINES.
           PERFORM SHOW-COUNTER.
           WRITE PL-REC AFTER ADVANCING ZN LINES.
           PERFORM SHOW-COUNTER.
           WRITE PL-REC BEFORE ADVANCING PAGE.
           PERFORM SHOW-COUNTER.
           WRITE PL-REC BEFORE ADVANCING 2 LINES.
           PERFORM SHOW-COUNTER.
           WRITE PL-REC AFTER ADVANCING PAGE.
           PERFORM SHOW-COUNTER.
           CLOSE PL.
           STOP RUN.
       SHOW-COUNTER.
           MOVE LINAGE-COUNTER TO LC-E.
           DISPLAY LC-E.
