      *>--- conformance-case
      *> id: SR-8_3_3_4_3-3
      *> rules: [SR-8.3.3.4.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.4.3 SR3 (Boolean literals). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXBOOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(8) VALUE BX"A5".
       01 B2 PIC 1(8).
       01 B3 PIC 1(4).
       PROCEDURE DIVISION.
           DISPLAY B1
           MOVE BX"3C" TO B2
           DISPLAY B2
           MOVE BX"F" TO B3
           DISPLAY B3
           STOP RUN.
