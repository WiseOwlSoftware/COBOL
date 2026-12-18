      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-8-legal
      *> rules: [2002-SR-13.16.36.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR8 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KEYTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL VALUE "10AAA20BBB30CCC".
          05 ENT OCCURS 3 TIMES
                 ASCENDING KEY IS ENT-KEY
                 INDEXED BY IX.
             10 ENT-KEY PIC 9(2).
             10 ENT-VAL PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SEARCH ALL ENT
               AT END DISPLAY "NOTFOUND"
               WHEN ENT-KEY (IX) = 20
                   DISPLAY ENT-VAL (IX)
           END-SEARCH
           SEARCH ALL ENT
               AT END DISPLAY "NOTFOUND"
               WHEN ENT-KEY (IX) = 25
                   DISPLAY ENT-VAL (IX)
           END-SEARCH
           STOP RUN.
