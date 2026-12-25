      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_44-2
      *> rules: [2002-GR-14.5.12.1.5-T14.44, 2014-GR-14.6.12.1.5-T14.54,
      *>    2014-GR-14.6.12.1.5-T14.60, 2002-GR-14.5.12.1.5-T14.49]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 44 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Table 14 row 44: EC-OO is the level-2 name for any predefined OO exception.
      *> 14.5.12.1.2 GR2: a USE naming a higher-level name of the same hierarchy is
      *> applicable. INVOKE of a null reference raises EC-OO-NULL (14.8.22.3 GR5),
      *> so the EC-OO declarative runs.
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOLVL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       D1-P.
           DISPLAY "EC-OO DECLARATIVE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           SET OBJ TO NULL
           DISPLAY "BEFORE"
           INVOKE OBJ "FOO"
           DISPLAY "AFTER"
           STOP RUN.
