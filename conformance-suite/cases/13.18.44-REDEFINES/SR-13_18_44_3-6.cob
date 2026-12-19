      *>--- conformance-case
      *> id: SR-13_18_44_3-6
      *> rules: [SR-13.18.44.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.44.3 SR6 (REDEFINES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 X PIC X(4) VALUE "ABCD".
          05 Y REDEFINES X.
             10 Y1 PIC X(2).
             10 Y2 PIC X(2).
       01 G2.
          05 X PIC X(4) VALUE "WXYZ".
          05 Y REDEFINES X.
             10 Y1 PIC X(2).
             10 Y2 PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY Y1 OF G1
           DISPLAY Y2 OF G2
           MOVE "QR" TO Y2 OF G1
           DISPLAY X OF G1
           DISPLAY X OF G2
           STOP RUN.
