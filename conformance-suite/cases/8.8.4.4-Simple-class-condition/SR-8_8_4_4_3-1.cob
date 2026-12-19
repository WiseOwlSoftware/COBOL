      *>--- conformance-case
      *> id: SR-8_8_4_4_3-1
      *> rules: [SR-8.8.4.4.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.4.3 SR1 (Simple class condition). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSCND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ALNUM PIC X(5) VALUE "12345".
       01 WS-ALPHA PIC X(5) VALUE "AB CD".
       01 WS-GRP.
          05 WS-G1 PIC 9(2) VALUE 12.
          05 WS-G2 PIC X(2) VALUE "3A".
       PROCEDURE DIVISION.
           IF WS-ALNUM IS NUMERIC
              DISPLAY "ALNUM NUMERIC"
           ELSE
              DISPLAY "ALNUM NOT NUMERIC"
           END-IF
           IF WS-ALPHA IS ALPHABETIC
              DISPLAY "ALPHA ALPHABETIC"
           ELSE
              DISPLAY "ALPHA NOT ALPHABETIC"
           END-IF
           IF WS-ALPHA IS NUMERIC
              DISPLAY "ALPHA NUMERIC"
           ELSE
              DISPLAY "ALPHA NOT NUMERIC"
           END-IF
           IF WS-GRP IS NUMERIC
              DISPLAY "GRP NUMERIC"
           ELSE
              DISPLAY "GRP NOT NUMERIC"
           END-IF
           MOVE "34" TO WS-G2
           IF WS-GRP IS NUMERIC
              DISPLAY "GRP NUMERIC"
           ELSE
              DISPLAY "GRP NOT NUMERIC"
           END-IF
           STOP RUN.
