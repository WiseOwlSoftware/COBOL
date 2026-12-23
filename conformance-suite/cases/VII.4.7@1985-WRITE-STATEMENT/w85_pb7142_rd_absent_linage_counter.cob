      *>--- conformance-case
      *> id: w85_pb7142_rd_absent_linage_counter
      *> rules: [1985-GR-VII.3.7.4-9, 1985-GR-VII.4.7.4-18]
      *> accept: [85]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> LINAGE-COUNTER and the end-of-page conditions follow the
      *> logical page whatever the medium holds. The file has no RECORD
      *> DELIMITER clause, and the program reads nothing back: how the
      *> representation of the printed page is kept on the medium is
      *> the implementor's (§1985:VII.4.7.4 GR16). The rules, checked
      *> with cite.py:
      *> - §1985:VII.3.7.4 GR9: the counter is "set to one at the time
      *>   an OPEN statement with the OUTPUT phrase is executed"; c.3
      *>   adds one for a WRITE with no ADVANCING phrase, c.2 adds the
      *>   ADVANCING amount, c.1 resets it to one for ADVANCING PAGE and
      *>   c.4 when the device is repositioned to the next logical page.
      *> - §1985:VII.4.7.4 GR18: an end-of-page condition occurs when a
      *>   WRITE with the END-OF-PAGE phrase brings the counter to the
      *>   footing, and an automatic page overflow, when a WRITE cannot
      *>   be accommodated in the page body, also runs the END-OF-PAGE
      *>   imperative after the record is presented on the next page.
      *> LINAGE 3, FOOTING 2. EXPECTED: the plain WRITE takes the
      *> counter from 1 to 2, the footing (EOP 1, LC 2); AFTER 2 would
      *> make 4 > 3, a page overflow (EOP 2, LC 1); AFTER PAGE resets
      *> it (LC 1, no phrase); BEFORE 3 overflows again (EOP 4, LC 1).
      *> Every WRITE 00. The counter is "an unsigned integer whose size
      *> is equal to the size of integer-1" (§1985:VII.1.3.7 p1), one
      *> digit here, so the one-character item it is moved to holds it
      *> whole.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDGR1LN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdgr1ln.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           LINAGE IS 3 LINES WITH FOOTING AT 2
               LINES AT TOP 1 LINES AT BOTTOM 1.
       01  R           PIC X(7).
       WORKING-STORAGE SECTION.
       01  FS          PIC XX.
       01  LINAGE-COUNTER-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "ALPHA" TO R.
           WRITE R AT END-OF-PAGE
           DISPLAY "EOP 1".
           MOVE LINAGE-COUNTER TO LINAGE-COUNTER-E
           DISPLAY "W " FS " LC " LINAGE-COUNTER-E.
           MOVE "BRAVO" TO R.
           WRITE R AFTER ADVANCING 2 LINES
               AT END-OF-PAGE
               DISPLAY "EOP 2".
           MOVE LINAGE-COUNTER TO LINAGE-COUNTER-E
           DISPLAY "W " FS " LC " LINAGE-COUNTER-E.
           MOVE "CHARLIE" TO R.
           WRITE R AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER TO LINAGE-COUNTER-E
           DISPLAY "W " FS " LC " LINAGE-COUNTER-E.
           MOVE "DELTA" TO R.
           WRITE R BEFORE ADVANCING 3 LINES
               AT END-OF-PAGE
               DISPLAY "EOP 4".
           MOVE LINAGE-COUNTER TO LINAGE-COUNTER-E
           DISPLAY "W " FS " LC " LINAGE-COUNTER-E.
           CLOSE F.
           STOP RUN.
