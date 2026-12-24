      *>--- conformance-case
      *> id: 2002-GR-14_8_46_3-2
      *> rules: [2002-GR-14.8.46.3-2, 2014-GR-14.9.46.3-2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:14.8.46.3 GR2 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Index items are excluded from 'the elements of the operand'.
      *> The test sets the index item with SET TO a literal, which is
      *> invalid, and DISPLAYs NUM-FLD, an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 T-ENT PIC X OCCURS 3 INDEXED BY TX.
       01 REC.
          05 NUM-FLD PIC 999 VALUE 42.
          05 IX-FLD USAGE INDEX.
       01 NUM-ED PIC ZZ9.
       PROCEDURE DIVISION.
           SET TX TO 1
           SET IX-FLD TO TX
           VALIDATE REC
           MOVE NUM-FLD TO NUM-ED
           DISPLAY NUM-ED
           DISPLAY "VALIDATE DONE"
           STOP RUN.
