      *>--- conformance-case
      *> id: GR-14_9_22_4-15
      *> rules: [GR-14.9.22.4-15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.4 GR15 (INSPECT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPCHR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STR PIC X(6) VALUE "ABCDEF".
       01 WS-R   PIC X    VALUE "*".
       01 WS-CNT PIC 9(2) VALUE 0.
       01  WS-CNT-E PIC Z9.
       PROCEDURE DIVISION.
           INSPECT WS-STR REPLACING CHARACTERS BY WS-R
               AFTER INITIAL "B" BEFORE INITIAL "E".
           DISPLAY WS-STR.
           INSPECT WS-STR TALLYING WS-CNT FOR ALL "*".
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY WS-CNT-E.
           STOP RUN.
