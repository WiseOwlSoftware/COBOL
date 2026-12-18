      *>--- conformance-case
      *> id: 2002-GR-14_8_34_3-5
      *> rules: [2002-GR-14.8.34.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.34.3 GR5 (SEARCH statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL-DATA.
          05 FILLER PIC X(12) VALUE "01A03B05C07D".
          05 FILLER PIC X(12) VALUE "02E04F06G08H".
       01 TBL REDEFINES TBL-DATA.
          05 GRP OCCURS 2 TIMES.
             10 ENT OCCURS 4 TIMES
                ASCENDING KEY IS K
                INDEXED BY IX.
                15 K PIC 99.
                15 V PIC X.
       01 G PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO G
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND"
               WHEN K (G, IX) = 6
                   DISPLAY V (G, IX)
           END-SEARCH
           MOVE 1 TO G
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND"
               WHEN K (G, IX) = 6
                   DISPLAY V (G, IX)
           END-SEARCH
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND"
               WHEN K (G, IX) = 7
                   DISPLAY V (G, IX)
           END-SEARCH
           STOP RUN.
