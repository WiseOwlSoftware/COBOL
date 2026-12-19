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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: A
      *> computer-name may identify the computer... (8.3.1.1.2.3); its
      *> formation is the implementor's, so MY-COMPUTER breaks the rule
      *> against naming a computer-name of its own; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SYSNM.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SOURCE-COMPUTER. SUITE-COMPUTER.
000600 OBJECT-COMPUTER. SUITE-COMPUTER.
000700 DATA DIVISION.
000800 WORKING-STORAGE SECTION.
000900 01 WS-MSG PIC X(16) VALUE "COMPUTER-NAME OK".
001000 PROCEDURE DIVISION.
001100     DISPLAY WS-MSG
001200     STOP RUN.
