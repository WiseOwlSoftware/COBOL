      *>--- conformance-case
      *> id: GR-14_7_4_3-1
      *> rules: [GR-14.7.4.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.7.4.3 GR1 (ROUNDED phrase). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDDEF.
       OPTIONS.
           DEFAULT ROUNDED MODE IS NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9V9 VALUE 2.5.
       01 B PIC 9V9 VALUE 3.5.
       01 R PIC 9.
       PROCEDURE DIVISION.
           COMPUTE R ROUNDED = A
           DISPLAY R
           COMPUTE R ROUNDED = B
           DISPLAY R
           STOP RUN.
