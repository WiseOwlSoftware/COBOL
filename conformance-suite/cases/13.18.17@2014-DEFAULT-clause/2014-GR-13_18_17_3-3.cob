      *>--- conformance-case
      *> id: 2014-GR-13_18_17_3-3
      *> rules: [2014-GR-13.18.17.3-3, 2014-SR-8.10-T1.47,
      *>    GR-13.18.17.4-3, 2002-GR-13.16.16.3-3, GR-13.18.17.4-4,
      *>    2014-GR-13.18.17.3-4, 2002-GR-13.16.16.3-4, 2014-GR-14.9.46.3-6,
      *>    2002-SR-8.10-T1.35, SR-8.10-T2.29]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.17.3 GR3 (DEFAULT clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> No DEFAULT clause, and DEFAULT NONE: the default value is
      *> that of INITIALIZE without VALUE, zero. DEFAULT 7 is the
      *> contrast: its relation check fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFAULTIMPLICITVALUES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC 99 VALUE 55.
       01 REC.
          05 A PIC 99 VALUE 7 DESTINATION D1.
          05 B PIC 99 VALUE 7 DEFAULT NONE.
          05 C PIC 99 VALUE 7 DEFAULT 7.
          05 TA PIC X INVALID WHEN A NOT = 0.
          05 TB PIC X INVALID WHEN B NOT = 0.
          05 TC PIC X INVALID WHEN C NOT = 0.
       01 MA PIC X VALIDATE-STATUS "R" WHEN ERROR FOR TA
                   VALIDATE-STATUS "V" WHEN NO ERROR FOR TA.
       01 MB PIC X VALIDATE-STATUS "R" WHEN ERROR FOR TB
                   VALIDATE-STATUS "V" WHEN NO ERROR FOR TB.
       01 MC PIC X VALIDATE-STATUS "R" WHEN ERROR FOR TC
                   VALIDATE-STATUS "V" WHEN NO ERROR FOR TC.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "XYXYXYpqr" TO REC
           VALIDATE REC
           DISPLAY "[" MA MB MC "]"
           IF D1 = 0
              DISPLAY "D1 ZERO"
           ELSE
              DISPLAY "D1 NOT ZERO"
           END-IF
           STOP RUN.
