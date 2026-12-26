      *>--- conformance-case
      *> id: SR-14_9_28_3-5
      *> rules: [SR-14.9.28.3-5, 2014-GR-14.9.27.3-9,
      *>    2014-SR-14.9.27.2-6, 2002-SR-14.8.27.2-6,
      *>    2002-GR-14.8.27.3-9, GR-14.9.28.4-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.3 SR5 (PERFORM statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM PIC X OCCURS 9 TIMES INDEXED BY IX.
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           SET IX TO 3
           PERFORM VARYING N FROM IX BY 2 UNTIL N > 7
               MOVE N TO N-E
               DISPLAY N-E
           END-PERFORM
           MOVE N TO N-E
           DISPLAY "END " N-E
           STOP RUN.
