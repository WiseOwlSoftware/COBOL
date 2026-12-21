      *>--- conformance-case
      *> id: GR-14_9_20_4-8
      *> rules: [GR-14.9.20.4-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.20.4 GR8 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       01 T-GRP.
           05 T-EL PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
           MOVE ALL "X" TO T-GRP
           MOVE 2 TO N
           INITIALIZE T-GRP
           MOVE 5 TO N
           DISPLAY "[" T-GRP "]"
           STOP RUN.
