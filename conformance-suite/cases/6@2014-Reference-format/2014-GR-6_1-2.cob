      *>--- conformance-case
      *> id: 2014-GR-6_1-2
      *> rules: [2014-GR-6.1-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:6.1 GR2 (Reference format). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       PROCEDURE DIVISION.
           DISPLAY "@#`~{}|\^ é§"
           DISPLAY N"@#`~{}|\^ é§"
           STOP RUN.
