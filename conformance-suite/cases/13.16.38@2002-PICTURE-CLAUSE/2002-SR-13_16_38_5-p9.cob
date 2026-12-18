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
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICFMT2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LOC-ITEM PICTURE +Z(4)9 LOCALE SIZE IS 12.
       01  LEN-OUT  PICTURE 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -123 TO LOC-ITEM
           MOVE FUNCTION LENGTH(LOC-ITEM) TO LEN-OUT
           DISPLAY LEN-OUT
           STOP RUN.
