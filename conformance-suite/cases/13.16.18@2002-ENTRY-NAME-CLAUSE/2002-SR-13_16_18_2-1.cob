      *>--- conformance-case
      *> id: 2002-SR-13_16_18_2-1
      *> rules: [2002-SR-13.16.18.2-1, 2014-SR-13.18.20.2-2,
      *>    2014-FMT-13.18.20.1, 2014-GR-14.9.19.3-5,
      *>    2002-FMT-13.16.18.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.18.2 SR1 (Entry-name clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FILLTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 PIC X(3) VALUE "ABC".
          05 A PIC 9(2) VALUE 12.
       PROCEDURE DIVISION.
           DISPLAY G.
           INITIALIZE G.
           DISPLAY G.
           STOP RUN.
