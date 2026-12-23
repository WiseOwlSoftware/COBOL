      *>--- conformance-case
      *> id: 2002-SR-6_2-p8-2
      *> rules: [2002-SR-6.2-p8, 2014-SR-6.3-p5, 2014-SR-6.3-p8]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2 p8 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MARGINR2.
       PROCEDURE DIVISION.
           DISPLAY "A".                                                 DISPLAY "JUNK BEYOND MARGIN R".
           DISPLAY "B"                                                  .  DISPLAY "MORE JUNK".
           STOP RUN.
