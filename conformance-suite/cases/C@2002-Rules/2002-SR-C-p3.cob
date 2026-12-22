      *>--- conformance-case
      *> id: 2002-SR-C-p3
      *> rules: [2002-SR-C-p3, 2014-SR-B.1-p2, 2014-SR-B.1-p3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C p3 (?). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNDER_SCORE1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS_COUNT-1 PIC 9(2) VALUE 5.
       01 WS-COUNT_1 PIC 9(2) VALUE 7.
       01 WS_TOTAL_2 PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN_PARA-1.
           DISPLAY WS_COUNT-1
           DISPLAY WS-COUNT_1
           ADD WS_COUNT-1 WS-COUNT_1 GIVING WS_TOTAL_2
           DISPLAY WS_TOTAL_2
           STOP RUN.
