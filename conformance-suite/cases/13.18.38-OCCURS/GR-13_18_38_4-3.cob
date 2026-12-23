      *>--- conformance-case
      *> id: GR-13_18_38_4-3
      *> rules: [GR-13.18.38.4-3, 2014-FMT-13.18.38.1,
      *>    2014-GR-13.18.38.3-3, 2014-FMT-14.9.34.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.38.4 GR3 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KEYORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 INIT-DATA PIC X(10) VALUE "2A1B2C1A3B".
       01 TBL REDEFINES INIT-DATA.
          05 ENT OCCURS 5 TIMES
                ASCENDING KEY IS K1
                DESCENDING KEY IS K2
                INDEXED BY IX.
             10 K1 PIC 9.
             10 K2 PIC X.
       01 WS-I PIC 9.
       01 WS-POS PIC 9.
       PROCEDURE DIVISION.
           SORT ENT
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 5
              DISPLAY ENT(WS-I)
           END-PERFORM
           SEARCH ALL ENT
              AT END DISPLAY "NOT FOUND"
              WHEN K1(IX) = 2 AND K2(IX) = "A"
                 SET WS-POS TO IX
                 DISPLAY "FOUND " WS-POS
           END-SEARCH
           STOP RUN.
