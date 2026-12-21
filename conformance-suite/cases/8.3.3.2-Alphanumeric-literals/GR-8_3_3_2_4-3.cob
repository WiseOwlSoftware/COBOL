      *>--- conformance-case
      *> id: GR-8_3_3_2_4-3
      *> rules: [GR-8.3.3.2.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.2.4 GR3 (Alphanumeric literals). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALITTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5).
       PROCEDURE DIVISION.
           DISPLAY "HELLO"
           DISPLAY "IT""S"
           MOVE "ABC" TO WS-X
           DISPLAY "[" WS-X "]"
           IF WS-X = "ABC"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
