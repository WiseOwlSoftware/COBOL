      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_64-2
      *> rules: [2002-GR-14.5.12.1.5-T14.64, 2014-GR-14.6.12.1.5-T14.75, 2002-GR-14.8.4.3-3]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 64 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-PROGRAM-NOT-FOUND CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECPNF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PGM-NAME PIC X(8) VALUE "NOSUCHPG".
       PROCEDURE DIVISION.
       DECLARATIVES.
       NF-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-NOT-FOUND.
       NF-PARA.
           DISPLAY "NOT-FOUND".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE".
           CALL PGM-NAME.
           DISPLAY "AFTER".
           STOP RUN.
