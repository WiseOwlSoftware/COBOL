      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-9
      *> rules: [GR-13.18.60.4-10, 2002-GR-13.16.58.3-9,
      *>    2014-GR-13.18.60.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.3 GR9 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.60.4 GR10: SAVE-IX holds a value that corresponds
      *> to an occurrence number. Fails if IX is not 4 again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  SAVE-IX USAGE INDEX.
       01  N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO TBL.
           SET IX TO 4.
           SET SAVE-IX TO IX.
           SET IX TO 1.
           SET IX TO SAVE-IX.
           SET N TO IX.
           MOVE N TO N-E
           DISPLAY N-E.
           DISPLAY ELEM (IX).
           STOP RUN.
