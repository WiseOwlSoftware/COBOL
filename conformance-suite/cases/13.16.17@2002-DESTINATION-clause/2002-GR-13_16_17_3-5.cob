      *>--- conformance-case
      *> id: 2002-GR-13_16_17_3-5
      *> rules: [2002-GR-13.16.17.3-5, 2014-GR-13.18.18.3-5,
      *>    2014-SR-13.18.18.2-1, 2002-SR-13.16.17.2-1,
      *>    SR-13.18.18.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.17.3 GR5 (DESTINATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Suite portability rule: no unedited numeric item may be
      *> DISPLAYed, yet line 17 DISPLAYs OUT-ITEM (3) and OUT-ITEM (1),
      *> which are PIC 9; OUT-ITEM must be alphanumeric; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTVARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IN-REC.
           05  IN-ITEM PIC 9 OCCURS 3 TIMES
               VARYING V1 FROM 1 BY 1
               DESTINATION IS OUT-ITEM (V1).
       01  OUT-TBL.
           05  OUT-ITEM PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "123" TO IN-REC
           MOVE ZEROS TO OUT-TBL
           VALIDATE IN-REC
           DISPLAY OUT-TBL
           DISPLAY OUT-ITEM (3) OUT-ITEM (1)
           STOP RUN.
