      *>--- conformance-case
      *> id: GR-14_8_3_3-L3_2
      *> rules: [GR-14.8.3.3-L3.2, 2014-FMT-13.16.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the expected 1010 and 0101 are DISPLAYs of USAGE
      *> BIT items, whose conversion to the device is the implementor's
      *> (§2023:14.9.11.4 GR1); comparing each item with a boolean
      *> literal and DISPLAYing a literal would be portable.
      *> §2023:14.8.3.3 GRL3.2 (Returning items). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R-GRP GROUP-USAGE BIT.
           05  R-A        PIC 1(4) USAGE BIT.
           05  R-B        PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION.
           MOVE B"0000" TO R-A
           MOVE B"0000" TO R-B
           CALL "SUBPG" RETURNING R-GRP
           DISPLAY R-A
           DISPLAY R-B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPG.
       DATA DIVISION.
       LINKAGE SECTION.
       01  RET            PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING RET.
           MOVE B"10100101" TO RET
           GOBACK.
       END PROGRAM SUBPG.
       END PROGRAM MAINPG.
