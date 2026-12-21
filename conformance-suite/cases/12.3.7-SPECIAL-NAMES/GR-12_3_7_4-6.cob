      *>--- conformance-case
      *> id: GR-12_3_7_4-6
      *> rules: [GR-12.3.7.4-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.7.4 GR6 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(9).
       01 WS-C PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD("A") TO WS-N
           MOVE FUNCTION CHAR(WS-N) TO WS-C
           IF WS-C = "A"
               DISPLAY "ROUNDTRIP OK"
           ELSE
               DISPLAY "ROUNDTRIP BAD"
           END-IF
           IF WS-N > 0
               DISPLAY "ORD POSITIVE"
           ELSE
               DISPLAY "ORD NOT POSITIVE"
           END-IF
           IF FUNCTION ORD("A") NOT = FUNCTION ORD("B")
               DISPLAY "ORDS DISTINCT"
           ELSE
               DISPLAY "ORDS SAME"
           END-IF
           STOP RUN.
