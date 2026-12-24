      *>--- conformance-case
      *> id: GR-13_18_60_4-15
      *> rules: [GR-13.18.60.4-15, 2014-GR-13.18.60.3-14,
      *>    2014-FMT-13.18.60.1, DOC-A.3-17]
      *> accept: {from: 2014}
      *> requires: [A.3-17]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.4 GR15 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FB64TEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F64     USAGE FLOAT-BINARY-64.
       01  D16     PIC 9(16).
       01  DFRAC   PIC 9.999.
       01  D16-E PIC ZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE 9007199254740991 TO F64
           MOVE F64 TO D16
           MOVE D16 TO D16-E
           DISPLAY D16-E
           MOVE 0.375 TO F64
           MOVE F64 TO DFRAC
           DISPLAY DFRAC
           STOP RUN.
