      *>--- conformance-case
      *> id: 1985-GR-VII_4_7_4-16
      *> rules: [1985-GR-VII.4.7.4-16, 1985-GR-VII.4.7.1-p1]
      *> accept: [85]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.7.4 GR9c.3 - "When the ADVANCING phrase of the
      *> WRITE statement is not specified, the LINAGE-COUNTER is
      *> incremented by the value one." Together with GR9c.2 ("When
      *> the ADVANCING identifier-2 or integer-1 phrase of the WRITE
      *> statement is specified, the LINAGE-COUNTER is incremented by
      *> integer-1 or the value of the data item referenced by
      *> identifier-2.") the counter, "the line number at which the
      *> device is positioned within the current page body" (GR9),
      *> shows the positioning §1985:VII.4.7.4 GR16 gives a WRITE
      *> without ADVANCING (as AFTER ADVANCING 1 LINE) without reading
      *> the printed file back. The page is 20 lines, so no write
      *> reaches the end of the page. OPEN OUTPUT positions the
      *> device at line 1:
      *>   after OPEN OUTPUT                    1
      *>   WRITE (no ADVANCING)                 2
      *>   WRITE AFTER ADVANCING 3 LINES        5
      *>   WRITE AFTER ADVANCING 0 LINES        5
      *>   WRITE BEFORE ADVANCING 2 LINES       7
      *> A WRITE without ADVANCING that left the counter at 1 or
      *> advanced it by 2 fails the second line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LN-FILE ASSIGN TO "w85c5-l.prt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  LN-FILE LINAGE IS 20 LINES.
       01  LN-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       PROCEDURE DIVISION.
       P-LINAGE.
           OPEN OUTPUT LN-FILE.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "OPEN OUTPUT              LC " WS-LC-E.
           MOVE "AAA" TO LN-REC.
           WRITE LN-REC.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "NO ADVANCING PHRASE      LC " WS-LC-E.
           MOVE "BBB" TO LN-REC.
           WRITE LN-REC AFTER ADVANCING 3 LINES.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER ADVANCING 3 LINES  LC " WS-LC-E.
           MOVE "CCC" TO LN-REC.
           WRITE LN-REC AFTER ADVANCING 0 LINES.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER ADVANCING 0 LINES  LC " WS-LC-E.
           MOVE "DDD" TO LN-REC.
           WRITE LN-REC BEFORE ADVANCING 2 LINES.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE ADVANCING 2 LINES LC " WS-LC-E.
           CLOSE LN-FILE.
           STOP RUN.
