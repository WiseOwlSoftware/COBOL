      *>--- conformance-case
      *> id: 2002-GR-14_8_21_3-3
      *> rules: [2002-GR-14.8.21.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.3 GR3 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPGR3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(5) VALUE 12021.
       01 WS-CNT PIC 9(2) VALUE 0.
       01 WS-S   PIC S9(4) VALUE -1201.
       01 WS-E   PIC -9(4).
       01  WS-CNT-E PIC Z9.
       PROCEDURE DIVISION.
           INSPECT WS-NUM TALLYING WS-CNT FOR ALL "2".
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY WS-CNT-E.
           INSPECT WS-S REPLACING ALL "1" BY "3".
           MOVE WS-S TO WS-E.
           DISPLAY WS-E.
           STOP RUN.
