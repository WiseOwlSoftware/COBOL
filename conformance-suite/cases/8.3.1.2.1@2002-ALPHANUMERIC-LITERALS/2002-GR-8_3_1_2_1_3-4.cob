      *>--- conformance-case
      *> id: 2002-GR-8_3_1_2_1_3-4
      *> rules: [2002-GR-8.3.1.2.1.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.1.3 GR4 (Alphanumeric literals). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  G1           PIC X.
           05  G2           PIC X.
       PROCEDURE DIVISION.
           MOVE X"405B" TO G
           IF G1 = X"40" AND G2 = X"5B"
               DISPLAY "EACH-SEQUENCE-ONE-CHAR"
           ELSE
               DISPLAY "MAPPING-WRONG"
           END-IF
           STOP RUN.
