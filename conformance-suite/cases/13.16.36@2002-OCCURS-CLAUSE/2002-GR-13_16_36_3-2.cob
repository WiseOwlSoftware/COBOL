      *>--- conformance-case
      *> id: 2002-GR-13_16_36_3-2
      *> rules: [2002-GR-13.16.36.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.3 GR2 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXRNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 N PIC S99 SIGN LEADING SEPARATE.
       01  N-E PIC +99.
       PROCEDURE DIVISION.
           SET IX TO 5
           SET IX UP BY 5
           SET N TO IX
           MOVE N TO N-E
           DISPLAY N-E
           SET IX TO 1
           SET IX DOWN BY 5
           SET N TO IX
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
