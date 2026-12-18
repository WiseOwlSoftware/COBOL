      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_23
      *> rules: [2002-GR-14.5.12.1.5-T14.23]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 23 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLOWUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-PARA.
           DISPLAY "IN USE".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE".
           PERFORM SZ-ERR.
           DISPLAY "AFTER".
           STOP RUN.
