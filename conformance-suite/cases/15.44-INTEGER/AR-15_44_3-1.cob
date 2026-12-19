      *>--- conformance-case
      *> id: AR-15_44_3-1
      *> rules: [AR-15.44.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.44.3 AR1 (INTEGER function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NEG  PIC S9V9 VALUE -1.5.
       01 W-POS  PIC 9V9  VALUE 2.7.
       01 W-OUT  PIC -9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION INTEGER (W-NEG) TO W-OUT
           DISPLAY W-OUT
           MOVE FUNCTION INTEGER (W-POS) TO W-OUT
           DISPLAY W-OUT
           MOVE FUNCTION INTEGER (-0.5) TO W-OUT
           DISPLAY W-OUT
           STOP RUN.
