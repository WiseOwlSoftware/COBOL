      *>--- conformance-case
      *> id: 2002-GR-13_16_56_3-3
      *> rules: [2002-GR-13.16.56.3-3, 2014-GR-13.18.58.3-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.56.3 GR3 (TYPEDEF clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDEFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PAIR-T TYPEDEF.
          05 A PIC X(3).
          05 B PIC 9(2).
       01 P1 TYPE PAIR-T.
       01  B-E1 PIC Z9.
       PROCEDURE DIVISION.
           MOVE "ABC" TO A OF P1
           MOVE 42 TO B OF P1
           DISPLAY P1
           MOVE B OF P1 TO B-E1
           DISPLAY B-E1
           STOP RUN.
