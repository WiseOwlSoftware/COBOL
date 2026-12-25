      *>--- conformance-case
      *> id: 2002-GR-13_16_11_3-4
      *> rules: [2002-GR-13.16.11.3-4, 2014-GR-13.18.11.3-4,
      *>    GR-13.18.11.4-4]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.11.3 GR4 (CLASS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 13.16.60.3 GR6: when neither ERROR nor NO ERROR takes effect,
      *> the VALIDATE-STATUS item is implicitly INITIALIZEd, so ST
      *> becomes a space, not '-'; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSGR4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 CNT PIC 9.
          05 GRP CLASS IS NUMERIC.
             10 EL PIC X OCCURS 1 TO 4 DEPENDING ON CNT.
       01 ST PIC X VALIDATE-STATUS IS "N" WHEN NO ERROR
             FOR GRP.
       PROCEDURE DIVISION.
           MOVE 4 TO CNT
           MOVE "12AB" TO GRP
           MOVE 2 TO CNT
           MOVE "-" TO ST
           VALIDATE REC
           DISPLAY "[" ST "]"
           MOVE 4 TO CNT
           MOVE "12AB" TO GRP
           MOVE "-" TO ST
           VALIDATE REC
           DISPLAY "[" ST "]"
           STOP RUN.
