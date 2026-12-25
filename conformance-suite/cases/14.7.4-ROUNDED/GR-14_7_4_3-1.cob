      *>--- conformance-case
      *> id: GR-14_7_4_3-1
      *> rules: [GR-14.7.4.3-1, 2014-FMT-14.7.3.1, 2014-GR-14.7.3.2-1,
      *>    DOC-A.3-14, 2014-GR-14.7.3.2-2, GR-14.7.4.3-2]
      *> accept: {from: 2014}
      *> requires: [A.3-9]
      *> source-format: fixed
      *>---
      *> §2023:14.7.4.3 GR1 (ROUNDED phrase). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> GR2: "If the ROUNDED phrase is not specified, execution is as
      *> if ROUNDED MODE IS TRUNCATION had been specified." So the last
      *> COMPUTE, which has no ROUNDED phrase, stores 3 for 3.5. Fails
      *> if the mode of the DEFAULT ROUNDED clause is applied: 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDDEF.
       OPTIONS.
           DEFAULT ROUNDED MODE IS NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9V9 VALUE 2.5.
       01 B PIC 9V9 VALUE 3.5.
       01 R PIC 9.
       01  R-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE R ROUNDED = A
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R ROUNDED = B
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = B
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
