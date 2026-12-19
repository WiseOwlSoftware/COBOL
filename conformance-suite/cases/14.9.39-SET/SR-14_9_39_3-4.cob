      *>--- conformance-case
      *> id: SR-14_9_39_3-4
      *> rules: [SR-14.9.39.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR4 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X(4) OCCURS 5 TIMES INDEXED BY IDX.
       01  N    PIC 9(2) VALUE 0.
       01  M    PIC 9(2) VALUE 0.
       01  N-E PIC Z9.
       01  M-E PIC Z9.
       PROCEDURE DIVISION.
           SET IDX TO 3
           SET N TO IDX
           MOVE N TO N-E
           DISPLAY N-E
           SET IDX UP BY 2
           SET M TO IDX
           MOVE M TO M-E
           DISPLAY M-E
           STOP RUN.
