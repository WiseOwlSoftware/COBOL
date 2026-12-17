      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_103
      *> rules: [2002-GR-14.5.12.1.5-T14.103]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 103 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIZETR.
       >>TURN EC-SIZE-TRUNCATION CHECKING ON
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-TRUNCATION.
       D1-P.
           DISPLAY "TRUNCATED"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           ADD 1 TO A
           DISPLAY "CONTINUED"
           STOP RUN.
