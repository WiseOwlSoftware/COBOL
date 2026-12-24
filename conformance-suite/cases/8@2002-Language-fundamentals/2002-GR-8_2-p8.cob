      *>--- conformance-case
      *> id: 2002-GR-8_2-p8
      *> rules: [2002-GR-8.2-p8]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.2 p8 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LOCSET.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     LOCALE MY-LOC IS "C".
000700 DATA DIVISION.
000800 PROCEDURE DIVISION.
000900     SET LOCALE LC_ALL TO MY-LOC.
001000     DISPLAY "DONE".
001100     STOP RUN.
