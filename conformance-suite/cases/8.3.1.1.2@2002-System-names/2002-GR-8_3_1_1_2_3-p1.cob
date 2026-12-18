      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_2_3-p1
      *> rules: [2002-GR-8.3.1.1.2.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.2.3 p1 (System-names). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SYSNM.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SOURCE-COMPUTER. MY-COMPUTER.
000600 OBJECT-COMPUTER. MY-COMPUTER.
000700 DATA DIVISION.
000800 WORKING-STORAGE SECTION.
000900 01 WS-MSG PIC X(16) VALUE "COMPUTER-NAME OK".
001000 PROCEDURE DIVISION.
001100     DISPLAY WS-MSG
001200     STOP RUN.
