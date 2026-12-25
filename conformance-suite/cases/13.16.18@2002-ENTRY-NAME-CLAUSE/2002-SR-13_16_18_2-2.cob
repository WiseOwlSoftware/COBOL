      *>--- conformance-case
      *> id: 2002-SR-13_16_18_2-2
      *> rules: [2002-SR-13.16.18.2-2, 2014-SR-13.18.20.2-3,
      *>    2014-GR-13.18.20.3-1, 2002-GR-13.16.18.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.18.2 SR2 (Entry-name clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENTNAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 PIC X(3) VALUE "ABC".
          05 FILLER PIC X VALUE "-".
          05 WS-NUM PIC 9(2) VALUE 42.
       01  WS-NUM-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY WS-REC
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           STOP RUN.
