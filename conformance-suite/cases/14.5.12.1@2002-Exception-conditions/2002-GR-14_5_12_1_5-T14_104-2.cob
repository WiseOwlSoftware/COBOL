      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_104-2
      *> rules: [2002-GR-14.5.12.1.5-T14.104,
      *>    2014-GR-14.6.12.1.5-T14.115]
      *> accept: [2002, 2014]
      *> requires: [A.3-46, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 104 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-UNDERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UFTESTF.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC V9(5) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UF-SECTION SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-UNDERFLOW.
       UF-PARA.
           DISPLAY "UNDERFLOW".
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           COMPUTE R = 0.0000000001 ** 4 ** 4 ** 4 ** 4
           DISPLAY "NO UNDERFLOW"
           STOP RUN.
