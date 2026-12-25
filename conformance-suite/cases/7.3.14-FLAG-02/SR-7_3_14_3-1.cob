      *>--- conformance-case
      *> id: SR-7_3_14_3-1
      *> rules: [SR-7.3.14.3-1, FMT-7.3.14.2, 2014-FMT-7.3.11.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.3 SR1 (FLAG-02 directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.3.14.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. FLAGDIR.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-COUNT PIC 9 VALUE 1.
       01  WS-COUNT-E PIC X.
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
           MOVE WS-COUNT TO WS-COUNT-E
000800     DISPLAY "BEFORE " WS-COUNT-E
000900     ADD 1 TO WS-COUNT
001000     >>FLAG-02 ON
           MOVE WS-COUNT TO WS-COUNT-E
001100     DISPLAY "AFTER " WS-COUNT-E
001200     STOP RUN.
