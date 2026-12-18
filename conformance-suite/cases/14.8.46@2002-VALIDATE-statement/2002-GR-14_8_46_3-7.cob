      *>--- conformance-case
      *> id: 2002-GR-14_8_46_3-7
      *> rules: [2002-GR-14.8.46.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.46.3 GR7 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALOCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT-X PIC 99 VALUE 0.
       01 TBL.
          05 ENT OCCURS 3 TIMES.
             10 X PIC 99 DESTINATION IS OUT-X.
       PROCEDURE DIVISION.
           MOVE 11 TO X(1)
           MOVE 22 TO X(2)
           MOVE 33 TO X(3)
           VALIDATE X(2)
           DISPLAY OUT-X
           VALIDATE X(3)
           DISPLAY OUT-X
           STOP RUN.
