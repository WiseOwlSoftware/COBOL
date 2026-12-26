      *>--- conformance-case
      *> id: 2002-GR-7_1_3_3-2
      *> rules: [2002-GR-7.1.3.3-2, 2014-GR-7.2.3.3-2,
      *>    2002-GR-7.1.3.3-8, 2014-GR-7.2.3.3-8]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.1.3.3 GR2 (REPLACE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPL1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OLD-ITEM PIC X(3) VALUE "OLD".
       01 NEW-ITEM PIC X(3) VALUE "NEW".
       REPLACE ==OLD-ITEM== BY ==NEW-ITEM==.
       PROCEDURE DIVISION.
           DISPLAY OLD-ITEM
           REPLACE OFF.
           DISPLAY OLD-ITEM
           STOP RUN.
