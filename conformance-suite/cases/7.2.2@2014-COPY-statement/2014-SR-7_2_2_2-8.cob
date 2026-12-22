      *>--- conformance-case
      *> id: 2014-SR-7_2_2_2-8
      *> rules: [2014-SR-7.2.2.2-8]
      *> accept: [2014]
      *> files: [LBWORD.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.2.2 SR8 (COPY statement). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY LBWORD REPLACING ==ALPHA-
      -    ITEM== BY ==BETA-
      -    ITEM==.
       PROCEDURE DIVISION.
           DISPLAY BETA-ITEM
           STOP RUN.
