      *>--- conformance-case
      *> id: 2002-SR-14_8_40_2-3
      *> rules: [2002-SR-14.8.40.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.40.2 SR3 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99 VALUE 10.
       01 Z PIC 99.9.
       01  X-E PIC Z9.
       PROCEDURE DIVISION.
           SUBTRACT 3 FROM X.
           MOVE X TO X-E
           DISPLAY X-E.
           SUBTRACT -5 FROM X.
           MOVE X TO X-E
           DISPLAY X-E.
           SUBTRACT 4 1.5 FROM 20 GIVING Z.
           DISPLAY Z.
           STOP RUN.
