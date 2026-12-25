      *>--- conformance-case
      *> id: GR-11_9_6_3-1
      *> rules: [GR-11.9.6.3-1, 2014-FMT-11.9.5.1, 2014-GR-11.9.5.2-1,
      *>    DOC-A.3-9, GR-14.7.4.3-1, 2014-DOC-A.3-4,
      *>    2014-GR-14.7.3.2-1]
      *> accept: {from: 2014}
      *> requires: [A.3-9, A.3-14]
      *> source-format: fixed
      *>---
      *> §2023:11.9.6.3 GR1 (DEFAULT ROUNDED clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The clause applies to an explicit ROUNDED phrase. The last
      *> COMPUTE has none, so 3.5 is truncated to 3; a clause applied
      *> to every store gives 4.
      *> The ROUNDED phrase of ADD has no MODE phrase either: 2.5 is
      *> stored as 2. A clause that reaches COMPUTE alone gives 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFRND.
       OPTIONS.
           DEFAULT ROUNDED MODE IS NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       01 Y PIC 9.
       01 Z PIC 9.
       01 W PIC 9 VALUE 0.
       01  X-E PIC X.
       01  Y-E PIC X.
       01  Z-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE X ROUNDED = 2.5
           COMPUTE Y ROUNDED = 3.5
           COMPUTE Z ROUNDED MODE IS NEAREST-AWAY-FROM-ZERO = 2.5
           MOVE X TO X-E
           DISPLAY X-E
           MOVE Y TO Y-E
           DISPLAY Y-E
           MOVE Z TO Z-E
           DISPLAY Z-E
           COMPUTE X = 3.5
           MOVE X TO X-E
           DISPLAY X-E
           ADD 2.5 TO W ROUNDED
           MOVE W TO X-E
           DISPLAY X-E
           STOP RUN.
