      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-12
      *> rules: [2002-SR-13.16.58.2-12, 2014-SR-13.18.60.2-13,
      *>    SR-13.18.60.3-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.2 SR12 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USGIMPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NUM-ITEM PIC 9(3) VALUE 123.
       01  ALPHA-VIEW REDEFINES NUM-ITEM PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY ALPHA-VIEW
           STOP RUN.
