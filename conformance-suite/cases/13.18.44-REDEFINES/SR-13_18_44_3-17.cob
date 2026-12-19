      *>--- conformance-case
      *> id: SR-13_18_44_3-17
      *> rules: [SR-13.18.44.3-17]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.44.3 SR17 (REDEFINES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 N PIC 9 VALUE 3.
          05 HDR.
             10 A PIC X(4).
             10 B REDEFINES A PIC 9(4).
          05 T PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       01  B-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE "1234" TO A
           MOVE B TO B-E
           DISPLAY B-E
           ADD 1 TO B
           DISPLAY A
           STOP RUN.
