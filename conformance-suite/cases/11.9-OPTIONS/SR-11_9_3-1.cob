      *>--- conformance-case
      *> id: SR-11_9_3-1
      *> rules: [SR-11.9.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-9, A.3-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.9.3 SR1 (OPTIONS paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPTPRG.
       OPTIONS.
           DEFAULT ROUNDED MODE IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       01 Y PIC 9.
       01  X-E PIC X.
       01  Y-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE X ROUNDED = 7.8
           COMPUTE Y ROUNDED MODE IS NEAREST-AWAY-FROM-ZERO = 7.8
           MOVE X TO X-E
           DISPLAY X-E
           MOVE Y TO Y-E
           DISPLAY Y-E
           STOP RUN.
