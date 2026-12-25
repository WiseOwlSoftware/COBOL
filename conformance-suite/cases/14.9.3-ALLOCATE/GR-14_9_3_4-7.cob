      *>--- conformance-case
      *> id: GR-14_9_3_4-7
      *> rules: [GR-14.9.3.4-7, GR-8.5.1.2-p2, SR-8.10-T2.12,
      *>    2014-FMT-13.16.1, 2014-GR-14.9.3.3-7, FMT-14.9.3.2,
      *>    2014-SR-13.16.2-16, GR-14.9.3.4-4, SR-13.16.3-16,
      *>    2014-GR-14.9.3.3-4, 2014-GR-8.5.1.1-p2, 2014-SR-8.10-T1.31]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.3.4 GR7 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCINI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC BASED.
          05 A PIC X(3) VALUE "ABC".
          05 FILLER PIC X(2) VALUE "**".
          05 B PIC X(2).
          05 N PIC 9(3).
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
           ALLOCATE REC INITIALIZED
           DISPLAY "[" REC "]"
           MOVE N TO N-E
           DISPLAY "[" A "][" B "][" N-E "]"
           STOP RUN.
