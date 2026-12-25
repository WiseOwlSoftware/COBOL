      *>--- conformance-case
      *> id: AR-15_48_3-1
      *> rules: [AR-15.48.3-1, GR-15.3.1.2-p2, GR-15.3.1.3-p1,
      *>    GR-15.3.1.4-p2, RV-15.6-T21.42, 2014-GR-15.3.1.1.1-p2,
      *>    2014-GR-15.3.1.1.2-p1, 2014-GR-15.3.1.1.3-p2,
      *>    2014-AR-15.44.2-2, 2014-RV-15.44.3-1, RV-15.48.4-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.48.3 AR1 (INTEGER-OF-FORMATTED-DATE function). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (checked against the 2023 text, §2023:15.48.3
      *> AR1) by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The last value is 00:30 on 15 February 1995 (day 143951), an
      *> hour ahead of UTC, where it is still 14 February. The value is
      *> that of "the date represented by argument-2": day 143951.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOFDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(7).
       01 WS-D1 PIC X(8) VALUE "16010101".
       01 WS-D2 PIC X(10) VALUE "1601-12-31".
       01 WS-D3 PIC X(7) VALUE "1602001".
       01 WS-D4 PIC X(8) VALUE "1601-032".
       01 WS-D5 PIC X(20) VALUE "19950215T003000+0100".
       01  WS-N-E PIC ZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION INTEGER-OF-FORMATTED-DATE
                ("YYYYMMDD", WS-D1) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE FUNCTION INTEGER-OF-FORMATTED-DATE
                ("YYYY-MM-DD", WS-D2) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE FUNCTION INTEGER-OF-FORMATTED-DATE
                ("YYYYDDD", WS-D3) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE FUNCTION INTEGER-OF-FORMATTED-DATE
                ("YYYY-DDD", WS-D4) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE FUNCTION INTEGER-OF-FORMATTED-DATE
                ("YYYYMMDDThhmmss+hhmm", WS-D5) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
