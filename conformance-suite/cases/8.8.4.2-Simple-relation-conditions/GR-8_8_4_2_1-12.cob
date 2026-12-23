      *>--- conformance-case
      *> id: GR-8_8_4_2_1-12
      *> rules: [GR-8.8.4.2.12-p1, GR-8.8.4.2.1-12, GR-8.5.2.1-p2,
      *>    GR-8.8.4.2.12-p3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.1 GR12 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTYPCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 POINT-T TYPEDEF STRONG.
          05 PX PIC 9(3).
          05 PY PIC 9(3).
       01 P1 TYPE POINT-T.
       01 P2 TYPE POINT-T.
       PROCEDURE DIVISION.
           MOVE 1 TO PX OF P1
           MOVE 2 TO PY OF P1
           MOVE P1 TO P2
           IF P1 = P2
              DISPLAY "EQUAL"
           ELSE
              DISPLAY "NOT EQUAL"
           END-IF
           MOVE 3 TO PY OF P2
           IF P1 = P2
              DISPLAY "EQUAL"
           ELSE
              DISPLAY "NOT EQUAL"
           END-IF
           IF P1 < P2
              DISPLAY "LESS"
           ELSE
              DISPLAY "NOT LESS"
           END-IF
           STOP RUN.
