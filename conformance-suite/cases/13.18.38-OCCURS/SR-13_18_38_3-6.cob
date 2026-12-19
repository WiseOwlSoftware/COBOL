      *>--- conformance-case
      *> id: SR-13_18_38_3-6
      *> rules: [SR-13.18.38.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.38.3 SR6 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCKEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-DATA PIC X(10) VALUE "1020304050".
       01 T-REC REDEFINES T-DATA.
          05 T-ENT PIC 99 OCCURS 5 TIMES
                ASCENDING KEY IS T-ENT
                INDEXED BY IX.
       01 W PIC 9.
       01  W-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SEARCH ALL T-ENT
               AT END DISPLAY "NOT FOUND 30"
               WHEN T-ENT (IX) = 30
                   SET W TO IX
                   MOVE W TO W-E
                   DISPLAY "FOUND " W-E
           END-SEARCH
           SEARCH ALL T-ENT
               AT END DISPLAY "NOT FOUND 35"
               WHEN T-ENT (IX) = 35
                   SET W TO IX
                   MOVE W TO W-E
                   DISPLAY "FOUND " W-E
           END-SEARCH
           STOP RUN.
