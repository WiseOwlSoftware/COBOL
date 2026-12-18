      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_42
      *> rules: [2002-GR-14.5.12.1.5-T14.42]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 42 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCMISS.
       PROCEDURE DIVISION.
       DECLARATIVES.
       LOC-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       LOC-ERR-PARA.
           DISPLAY "LOCALE MISSING".
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "NO EXCEPTION"
           ELSE
               DISPLAY "EXCEPTION"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
