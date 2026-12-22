      *>--- conformance-case
      *> id: SR-13_18_38_3-3
      *> rules: [SR-13.18.38.3-3, 2014-SR-13.18.38.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.38.3 SR3 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCKEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TV PIC X(5) VALUE "13579".
       01 T REDEFINES TV.
          05 E PIC 9 OCCURS 5 TIMES
               ASCENDING KEY IS E
               INDEXED BY IX.
       01 T2V PIC X(6) VALUE "A1B2C3".
       01 T2 REDEFINES T2V.
          05 R OCCURS 3 TIMES
               ASCENDING KEY IS K1 K2
               INDEXED BY JX.
             10 K1 PIC X.
             10 K2 PIC 9.
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SEARCH ALL E
               AT END DISPLAY "NOT FOUND 1"
               WHEN E (IX) = 7
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "FOUND " N-E
           END-SEARCH
           SEARCH ALL R
               AT END DISPLAY "NOT FOUND 2"
               WHEN K1 (JX) = "B" AND K2 (JX) = 2
                   SET N TO JX
                   MOVE N TO N-E
                   DISPLAY "FOUND " N-E
           END-SEARCH
           STOP RUN.
