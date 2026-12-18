      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_118
      *> rules: [2002-GR-14.5.12.1.5-T14.118]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 118 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-USER-ABC CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECUSER1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-ABC.
       U-ERR-PARA.
           DISPLAY "IN HANDLER"
           DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE"
           RAISE EXCEPTION EC-USER-ABC
           DISPLAY "AFTER"
           STOP RUN.
