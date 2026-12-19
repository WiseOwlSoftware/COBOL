      *>--- conformance-case
      *> id: 2002-GR-14_8_34_3-7
      *> rules: [2002-GR-14.8.34.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.34.3 GR7 (SEARCH statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHDUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL-DATA VALUE "1A2B2B3C".
          05 ENT OCCURS 4 TIMES ASCENDING KEY IS K INDEXED BY IX.
             10 K PIC 9.
             10 V PIC X.
       01 N PIC 9 VALUE 0.
       01  K-E1 PIC X.
       PROCEDURE DIVISION.
           SEARCH ALL ENT
             AT END DISPLAY "NOT FOUND"
             WHEN K (IX) = 2
               MOVE K (IX) TO K-E1
               DISPLAY "FOUND " K-E1 V (IX)
               SET N TO IX
               IF N = 2 OR N = 3
                 DISPLAY "INDEX OK"
               ELSE
                 DISPLAY "INDEX BAD"
               END-IF
           END-SEARCH
           STOP RUN.
