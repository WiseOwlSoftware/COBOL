      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-p2-legal
      *> rules: [2002-SR-13.16.38.5-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.5 p2 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC ZZ,ZZ9.99-.
       01 B PIC +ZZ9.
       01 C PIC $$$9.99.
       PROCEDURE DIVISION.
           MOVE -1234.5 TO A
           MOVE 7 TO B
           MOVE 12.3 TO C
           DISPLAY "[" A "]"
           DISPLAY "[" B "]"
           DISPLAY "[" C "]"
           STOP RUN.
