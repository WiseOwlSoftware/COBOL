      *>--- conformance-case
      *> id: 2014-GR-7_3_14_3-1
      *> rules: [2014-GR-7.3.14.3-1]
      *> accept: [2014]
      *> files: [s4ifcb1.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.14.3 GR1 (IF directive). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4G1.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>DEFINE XV AS 1
       >>DEFINE YV AS 2
       REPLACE ==TAG== BY =="REPLACED"== ==XV== BY ==YV==.
       >>IF XV = 1
           COPY s4ifcb1 REPLACING ==ZZ== BY =="COPY-TEXT-1"==.
           DISPLAY TAG.
       >>END-IF
       >>IF XV = 2
           DISPLAY "WRONG-DIRECTIVE-REPLACED".
       >>ELSE
           COPY s4ifcb1 REPLACING ==ZZ== BY =="COPY-TEXT-2"==.
           DISPLAY TAG.
       >>END-IF
           STOP RUN.
