      *>--- conformance-case
      *> id: GR-7_2_4_4-6
      *> rules: [GR-7.2.4.4-6, 2002-GR-7.1.3.3-6, 2014-GR-7.2.3.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.4 GR6 (REPLACE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Fails if OFF or LAST OFF is refused where no statement is
      *> active, or ALSO without an active statement keeps the
      *> statement from being active (:MSG: is not replaced).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPL1.
       REPLACE OFF.
       REPLACE LAST OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "START".
       PROCEDURE DIVISION.
       REPLACE ALSO ==:MSG:== BY =="HELLO"==.
           DISPLAY WS-X
           DISPLAY :MSG:
       REPLACE LAST OFF.
           STOP RUN.
