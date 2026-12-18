      *>--- conformance-case
      *> id: 2002-FMT-8_4_2_3_1
      *> rules: [2002-FMT-8.4.2.3.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.3.1 (Reference-modification). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMOD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STR PIC X(10) VALUE "ABCDEFGHIJ".
       01 WS-POS PIC 9(2) VALUE 3.
       01 WS-LEN PIC 9(2) VALUE 2.
       PROCEDURE DIVISION.
           DISPLAY WS-STR(3:4)
           DISPLAY WS-STR(8:)
           DISPLAY WS-STR(WS-POS:WS-LEN)
           DISPLAY WS-STR(WS-POS + 7:)
           DISPLAY WS-STR(1:1)
           STOP RUN.
