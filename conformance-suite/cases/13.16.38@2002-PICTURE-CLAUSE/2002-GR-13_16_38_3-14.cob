      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-14
      *> rules: [2002-GR-13.16.38.3-14, 2014-GR-13.18.40.3-14,
      *>    GR-13.18.40.4-15]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR14 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALZPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A.
          05 ED-A PIC ZZ9.
       01 REC-A-X REDEFINES REC-A PIC X(3).
       01 ST-A PIC X
             VALIDATE-STATUS IS "N" WHEN NO ERROR ON FORMAT FOR ED-A
             VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT FOR ED-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "?" TO ST-A
           MOVE " 12" TO REC-A-X
           VALIDATE REC-A
           DISPLAY "A " ST-A
           MOVE "?" TO ST-A
           MOVE "012" TO REC-A-X
           VALIDATE REC-A
           DISPLAY "B " ST-A
           STOP RUN.
