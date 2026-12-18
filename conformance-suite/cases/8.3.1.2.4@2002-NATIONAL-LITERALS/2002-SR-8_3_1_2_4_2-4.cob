      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_4_2-4
      *> rules: [2002-SR-8.3.1.2.4.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.4.2 SR4 (National literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NXHEX2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N1 PIC N(8).
       01 WS-N2 PIC N(8).
       PROCEDURE DIVISION.
           MOVE NX"00AB00CD00EF00FA" TO WS-N1
           MOVE NX"00AB00CD00EF00FA" TO WS-N2
           IF WS-N1 = WS-N2
               DISPLAY "SAME HEX EQUAL"
           ELSE
               DISPLAY "SAME HEX NOT EQUAL"
           END-IF
           MOVE NX"00AB00CD00EF00FB" TO WS-N2
           IF WS-N1 = WS-N2
               DISPLAY "DIFF HEX EQUAL"
           ELSE
               DISPLAY "DIFF HEX NOT EQUAL"
           END-IF
           STOP RUN.
