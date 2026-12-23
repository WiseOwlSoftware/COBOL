      *>--- conformance-case
      *> id: 2002-GR-8_1_1-2-2
      *> rules: [2002-GR-8.1.1-2, 2014-GR-8.1.1-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 GR2 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Every national character takes the same number of bytes: two
      *> for a character outside ASCII (the CJK ideograph) and for an
      *> ASCII letter alike, and a PIC N(2) item holds two characters in
      *> four bytes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATWIDE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N2 PIC N(2) VALUE N"日a".
       01 B PIC 9(4).
       01 R PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE B = FUNCTION BYTE-LENGTH(N"日")
           MOVE B TO R DISPLAY R
           COMPUTE B = FUNCTION BYTE-LENGTH(N"a")
           MOVE B TO R DISPLAY R
           COMPUTE B = FUNCTION BYTE-LENGTH(N2)
           MOVE B TO R DISPLAY R
           STOP RUN.
