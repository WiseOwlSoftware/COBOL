      *>--- conformance-case
      *> id: 2002-GR-6-2-2
      *> rules: [2002-GR-6-2, 2014-SR-6.3.3-2, 2014-GR-6.1-2,
      *>    2002-SR-6.2.3-2, 2014-GR-6.5-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:6 GR2 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LONGL.
       PROCEDURE DIVISION.
       DISPLAY "FIRST" DISPLAY "XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX" DISP
      -    LAY "LINE0" DISPLAY "XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX" DISP
      -    LAY "LINE1" DISPLAY "XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX" DISP
      -    LAY "LINE2" DISPLAY "XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX" DISP
      -    LAY "LINE3" DISPLAY "XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX" DISP
      -    LAY "LINE4" DISPLAY "XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX" DISP
      -    LAY "END"
           STOP RUN.
