      *>--- conformance-case
      *> id: 2014-GR-7_3_10_3-1
      *> rules: [2014-GR-7.3.10.3-1]
      *> accept: [2014]
      *> files: [s4evcb1.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.10.3 GR1 (EVALUATE directive). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4G2.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>DEFINE XV AS 1
       >>DEFINE YV AS 2
       REPLACE ==TAG== BY =="REPLACED"== ==XV== BY ==YV==.
       >>EVALUATE XV
       >>WHEN 2
           DISPLAY "WRONG-DIRECTIVE-REPLACED".
       >>WHEN OTHER
           COPY s4evcb1 REPLACING ==ZZ== BY =="COPY-TEXT-2"==.
           DISPLAY TAG.
       >>END-EVALUATE
           STOP RUN.
