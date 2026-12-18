      *>--- conformance-case
      *> id: 2002-SR-8_4_2_3_2-1-legal
      *> rules: [2002-SR-8.4.2.3.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.3.2 SR1 (Reference-modification). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMODT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ALNUM   PIC X(6) VALUE "ABCDEF".
       01 WS-ALPHA   PIC A(5) VALUE "HELLO".
       01 WS-NUM     PIC 9(5) VALUE 12345.
       01 WS-NUMED   PIC 999.99.
       01 WS-GRP.
          05 WS-G1   PIC X(2) VALUE "PQ".
          05 WS-G2   PIC 9(2) VALUE 78.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 12.5 TO WS-NUMED
           DISPLAY WS-ALNUM(2:3)
           DISPLAY WS-ALPHA(2:3)
           DISPLAY WS-NUM(2:3)
           DISPLAY WS-NUMED(4:3)
           DISPLAY WS-GRP(2:2)
           STOP RUN.
