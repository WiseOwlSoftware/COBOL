      *>--- conformance-case
      *> id: SR-13_18_60_3-13
      *> rules: [SR-13.18.60.3-13, 2014-SR-13.18.60.2-13,
      *>    2002-SR-13.16.58.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR13 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USGIMPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NUM-ITEM PIC 9(3) VALUE 42.
       01 NUM-ALPHA REDEFINES NUM-ITEM PIC X(3).
       01 NAT-ITEM PIC N(2) VALUE N"AB".
       01 LEN-OUT PIC 9(2).
       01  LEN-OUT-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY NUM-ALPHA
           MOVE FUNCTION LENGTH (NAT-ITEM) TO LEN-OUT
           MOVE LEN-OUT TO LEN-OUT-E
           DISPLAY LEN-OUT-E
           MOVE FUNCTION LENGTH (NUM-ITEM) TO LEN-OUT
           MOVE LEN-OUT TO LEN-OUT-E
           DISPLAY LEN-OUT-E
           STOP RUN.
