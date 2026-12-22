      *>--- conformance-case
      *> id: GR-8_4_3_10_4-1
      *> rules: [GR-8.4.3.10.4-1, 2014-GR-8.4.2.10.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.10.4 GR1 (NULL address pointer and message tag
      *> content). An output test: the program must translate and run at
      *> 2023 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NULLPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ITEM PIC X(4) VALUE "ABCD".
       01 WS-PTR USAGE POINTER.
       PROCEDURE DIVISION.
           SET WS-PTR TO NULL
           IF WS-PTR = NULL
               DISPLAY "PTR IS NULL"
           ELSE
               DISPLAY "PTR NOT NULL"
           END-IF
           SET WS-PTR TO ADDRESS OF WS-ITEM
           IF WS-PTR = NULL
               DISPLAY "ADDR IS NULL"
           ELSE
               DISPLAY "ADDR NOT NULL"
           END-IF
           IF WS-PTR NOT = NULL
               DISPLAY "DIFFERS FROM NULL"
           END-IF
           STOP RUN.
