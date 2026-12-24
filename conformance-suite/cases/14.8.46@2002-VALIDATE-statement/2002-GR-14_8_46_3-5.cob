      *>--- conformance-case
      *> id: 2002-GR-14_8_46_3-5
      *> rules: [2002-GR-14.8.46.3-5, 2014-GR-14.9.46.3-5]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:14.8.46.3 GR5 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALSTAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A-NUM PIC 9(3).
          05 B-NUM PIC 9(3).
       01 ST-A PIC X
             VALIDATE-STATUS IS "F" WHEN ERROR ON FORMAT
             FOR A-NUM.
       01 ST-B PIC X
             VALIDATE-STATUS IS "V" WHEN NO ERROR ON FORMAT
             FOR B-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "1X3123" TO REC
           MOVE "N" TO ST-A
           MOVE "N" TO ST-B
           VALIDATE REC
           DISPLAY REC
           DISPLAY ST-A
           DISPLAY ST-B
           STOP RUN.
