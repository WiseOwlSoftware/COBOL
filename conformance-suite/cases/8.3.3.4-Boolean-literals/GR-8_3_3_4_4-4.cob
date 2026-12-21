      *>--- conformance-case
      *> id: GR-8_3_3_4_4-4
      *> rules: [GR-8.3.3.4.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.4.4 GR4 (Boolean literals). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. BOOLZL.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-BOOL PIC 1(4) VALUE B"1111".
000600 PROCEDURE DIVISION.
000700     DISPLAY WS-BOOL
000800     MOVE B"" TO WS-BOOL
000900     DISPLAY WS-BOOL
001000     STOP RUN.
