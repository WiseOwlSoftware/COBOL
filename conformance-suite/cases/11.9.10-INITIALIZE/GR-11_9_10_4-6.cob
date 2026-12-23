      *>--- conformance-case
      *> id: GR-11_9_10_4-6
      *> rules: [GR-11.9.10.4-6, GR-A.2-19]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:11.9.10.4 GR6 (INITIALIZE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCINI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR POINTER.
       01 REC BASED.
          05 A PIC X(3).
          05 N PIC 9(3).
          05 V PIC X(2) VALUE "HI".
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
           ALLOCATE REC INITIALIZED RETURNING PTR
           DISPLAY "[" A "]"
           MOVE N TO N-E
           DISPLAY N-E
           DISPLAY V
           FREE PTR
           STOP RUN.
