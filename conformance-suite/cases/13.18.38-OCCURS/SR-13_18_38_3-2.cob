      *>--- conformance-case
      *> id: SR-13_18_38_3-2
      *> rules: [SR-13.18.38.3-2, 2014-SR-13.18.38.2-2, 2014-SR-13.18.38.2-8, FMT-13.18.38.2, 2014-GR-13.18.38.3-3, GR-13.18.38.4-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR2 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.38.4 GR3: the KEY phrase of this occurs-depending
      *> table says that its values ascend. The search for 5 looks
      *> above the middle element: a compiler that takes the order as
      *> descending, or none, looks below it and does not find 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCKEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COUNT PIC 9 VALUE 3.
       01  WS-LEN   PIC 99.
       01  TBL.
           05  ENT OCCURS 1 TO 5 TIMES DEPENDING ON WS-COUNT
                   ASCENDING KEY IS ENT-KEY
                   INDEXED BY IX.
               10  ENT-KEY PIC 9.
               10  ENT-VAL PIC X.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO ENT-KEY (1)
           MOVE "A" TO ENT-VAL (1)
           MOVE 3 TO ENT-KEY (2)
           MOVE "B" TO ENT-VAL (2)
           MOVE 5 TO ENT-KEY (3)
           MOVE "C" TO ENT-VAL (3)
           MOVE FUNCTION LENGTH (TBL) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND"
               WHEN ENT-KEY (IX) = 3
                   DISPLAY ENT-VAL (IX)
           END-SEARCH
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND"
               WHEN ENT-KEY (IX) = 4
                   DISPLAY ENT-VAL (IX)
           END-SEARCH
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND"
               WHEN ENT-KEY (IX) = 5
                   DISPLAY ENT-VAL (IX)
           END-SEARCH
           STOP RUN.
