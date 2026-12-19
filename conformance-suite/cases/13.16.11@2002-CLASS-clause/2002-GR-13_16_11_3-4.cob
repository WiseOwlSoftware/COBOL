      *>--- conformance-case
      *> id: 2002-GR-13_16_11_3-4
      *> rules: [2002-GR-13.16.11.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.11.3 GR4 (CLASS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR4: rules 2 and 3 apply to each subordinate
      *> elementary item, except items not processed as a result of an
      *> OCCURS clause with a DEPENDING phrase; what the text leaves to
      *> the implementor, which this test does not show: B.2 item 35:
      *> for a variable-table, the content of an item whose occurrence
      *> number exceeds the DEPENDING ON value is undefined. While
      *> CNT=2, EL(3) and EL(4) hold undefined content, so 'AB' need not
      *> survive the raise back to 4 (undefined: §2002:B.2 item 35); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
           DISPLAY ST
           MOVE 4 TO CNT
           MOVE "12AB" TO GRP
           MOVE "-" TO ST
           VALIDATE REC
           DISPLAY ST
           STOP RUN.
