      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_2_6-p1
      *> rules: [2002-GR-8.3.1.1.2.6-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.2.6 p1 (System-names). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Which external-locale-names (system-names) must a
      *> conforming implementation's operating environment provide? And
      *> is there any observable effect of naming one in a LOCALE clause
      *> that a portable 2002 program can DISPLAY? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE MY-LOCALE IS "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(15) VALUE "LOCALE DECLARED".
       PROCEDURE DIVISION.
           DISPLAY WS-TEXT
           DISPLAY "DONE"
           STOP RUN.
