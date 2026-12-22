      *>--- conformance-case
      *> id: 2014-GR-7_3_19_2-4
      *> rules: [2014-GR-7.3.19.2-4]
      *> accept: [2014]
      *> files: [SFFIXED.cpy, SFFREE.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.19.2 GR4 (SOURCE FORMAT directive). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SFFLINE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY SFFREE.
           DISPLAY "GROUP FIXED".
       >>SOURCE FORMAT IS FREE
COPY SFFIXED.
DISPLAY "GROUP FREE".
STOP RUN.
