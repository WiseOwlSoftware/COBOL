      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-3
      *> rules: [2002-GR-13.16.58.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.3 GR3 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: "A
      *> data item with usage index, object reference, pointer, or
      *> program-pointer is ignored by the VALIDATE statement";
      *> NUM-ITEM, an unedited numeric item, is DISPLAYed; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAB-GRP.
           05  TAB-EL PIC X OCCURS 5 TIMES INDEXED BY X1.
       01  VAL-GRP.
           05  G-IDX  USAGE INDEX.
           05  G-TXT  PIC X VALUE "A".
       01  NUM-ITEM  PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET X1 TO 3
           SET G-IDX TO X1
           VALIDATE VAL-GRP
           SET X1 TO 1
           SET X1 TO G-IDX
           SET NUM-ITEM TO X1
           IF NUM-ITEM = 3
               DISPLAY "IDX 3"
           ELSE
               DISPLAY "IDX CHANGED"
           END-IF
           DISPLAY "TXT " G-TXT
           STOP RUN.
