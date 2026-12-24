      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_98
      *> rules: [2002-GR-14.5.12.1.5-T14.98,
      *>    2014-GR-14.6.12.1.5-T14.109]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 98 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSIZE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-1.
           DISPLAY "SIZE"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           DISPLAY "START"
           ADD 1 TO N
           DISPLAY "NOT REACHED"
           STOP RUN.
