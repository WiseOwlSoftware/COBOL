      *>--- conformance-case
      *> id: SR-13_18_38_3-5
      *> rules: [SR-13.18.38.3-5, 2014-FMT-13.18.38.1,
      *>    2014-SR-13.18.38.2-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR5 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KEYTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 3 TIMES
                 ASCENDING KEY IS K
                 INDEXED BY IX.
             10 K PIC 9.
             10 V PIC X.
       PROCEDURE DIVISION.
           MOVE "1A3B5C" TO TBL
           SEARCH ALL ENT
             AT END DISPLAY "NOTFOUND"
             WHEN K(IX) = 3
               DISPLAY V(IX)
           END-SEARCH
           SEARCH ALL ENT
             AT END DISPLAY "NOTFOUND"
             WHEN K(IX) = 4
               DISPLAY V(IX)
           END-SEARCH
           STOP RUN.
