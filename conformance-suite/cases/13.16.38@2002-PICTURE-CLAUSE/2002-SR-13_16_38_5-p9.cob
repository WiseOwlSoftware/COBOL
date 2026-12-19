      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-p9
      *> rules: [2002-SR-13.16.38.5-p9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.5 p9 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: the program DISPLAYs LEN-OUT PIC 99, an
      *> unedited numeric item. Format 2 GR16: "The number of character
      *> positions in the item is specified by integer-1" (12); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICFMT2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LOC-ITEM PICTURE +Z(4)9 LOCALE SIZE IS 12.
       01  LEN-OUT  PICTURE Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -123 TO LOC-ITEM
           MOVE FUNCTION LENGTH(LOC-ITEM) TO LEN-OUT
           DISPLAY LEN-OUT
           STOP RUN.
