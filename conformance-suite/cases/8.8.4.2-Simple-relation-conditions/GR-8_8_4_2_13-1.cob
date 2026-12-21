      *>--- conformance-case
      *> id: GR-8_8_4_2_13-1
      *> rules: [GR-8.8.4.2.13-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.13 GR1 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA.
          05 EA PIC X(10) OCCURS 5 TIMES INDEXED BY IA.
       01 TB.
          05 EB PIC X(3) OCCURS 5 TIMES INDEXED BY IB.
       PROCEDURE DIVISION.
           SET IA TO 2
           SET IB TO 3
           IF IA < IB
              DISPLAY "LESS"
           ELSE
              DISPLAY "NOT LESS"
           END-IF
           SET IA TO 3
           IF IA = IB
              DISPLAY "EQUAL"
           ELSE
              DISPLAY "NOT EQUAL"
           END-IF
           SET IA TO 4
           IF IA > IB
              DISPLAY "GREATER"
           ELSE
              DISPLAY "NOT GREATER"
           END-IF
           STOP RUN.
