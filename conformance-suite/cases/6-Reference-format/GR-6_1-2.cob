      *>--- conformance-case
      *> id: GR-6_1-2
      *> rules: [GR-6.1-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:6.1 GR2 (Reference format). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. REFFMT.
000300 PROCEDURE DIVISION.
000400*THIS IS A COMMENT LINE REMOVED BY LOGICAL CONVERSION
000500     DISPLAY "AB  CD"
000600     DISPLAY "ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ
000700-    "0123"
000800     STOP RUN.                                                    REFFMT01
