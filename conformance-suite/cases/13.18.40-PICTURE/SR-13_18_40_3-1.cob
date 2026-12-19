      *>--- conformance-case
      *> id: SR-13_18_40_3-1
      *> rules: [SR-13.18.40.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.40.3 SR1 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.40.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 ITEM-77 PIC X(3) VALUE "XYZ".
       01 ITEM-01 PIC 9(3) VALUE 123.
       01 GRP.
          05 FLD-A PIC X(2) VALUE "AB".
       01  ITEM-01-E PIC ZZ9.
       PROCEDURE DIVISION.
           DISPLAY ITEM-77
           MOVE ITEM-01 TO ITEM-01-E
           DISPLAY ITEM-01-E
           DISPLAY FLD-A
           STOP RUN.
