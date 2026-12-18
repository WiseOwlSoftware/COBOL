      *>--- conformance-case
      *> id: 2002-SR-12_2_4_2-1
      *> rules: [2002-SR-12.2.4.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.4.2 SR1 (SOURCE-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SRCCOMP.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SOURCE-COMPUTER.
000600 DATA DIVISION.
000700 WORKING-STORAGE SECTION.
000800 01 W-MSG PIC X(11) VALUE "SRC-COMP OK".
000900 PROCEDURE DIVISION.
001000     DISPLAY W-MSG
001100     STOP RUN.
