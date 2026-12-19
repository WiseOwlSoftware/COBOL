      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-T12_1
      *> rules: [2002-SR-13.16.38.5-T12.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.5 Table 12 row 1 (PICTURE clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PIC9TEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NUM-ITEM     PIC 9(3) VALUE 42.
       01 NUM-EDITED   PIC 999.99.
       01 ALNUM-ITEM   PIC 99XX.
       01 ALNUM-EDITED PIC 99/XX.
       01 NUM-SRC      PIC 9V9 VALUE 7.5.
       01  NUM-ITEM-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE NUM-ITEM TO NUM-ITEM-E
           DISPLAY NUM-ITEM-E
           MOVE NUM-SRC TO NUM-EDITED
           DISPLAY NUM-EDITED
           MOVE "12AB" TO ALNUM-ITEM
           DISPLAY ALNUM-ITEM
           MOVE "12AB" TO ALNUM-EDITED
           DISPLAY ALNUM-EDITED
           STOP RUN.
