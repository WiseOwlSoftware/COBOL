      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_50
      *> rules: [2002-GR-14.5.12.1.5-T14.50]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 50 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECOORES.
       >>TURN EC-OO-RESOURCE CHECKING ON
       PROCEDURE DIVISION.
       DECLARATIVES.
       OO-RES SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-RESOURCE.
       OO-RES-PARA.
           DISPLAY "RESOURCE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
