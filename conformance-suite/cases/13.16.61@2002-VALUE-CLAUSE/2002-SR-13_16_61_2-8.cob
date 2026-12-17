      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-8
      *> rules: [2002-SR-13.16.61.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR8 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EDVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NE-ITEM  PIC ZZ9 VALUE "007".
       01  AE-ITEM  PIC XBX VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY NE-ITEM
           DISPLAY AE-ITEM
           STOP RUN.
