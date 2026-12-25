      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_10
      *> rules: [2014-GR-14.6.12.1.5-T14.10, GR-14.6.13.1.6-T13.11,
      *>    2002-GR-14.5.12.1.5-T14.9]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 10 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r31 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> EC-BOUND-REF-MOD is Fatal (Table 14): the declarative completes
      *> normally, so the run unit terminates abnormally
      *> (ISO 2014 14.6.12.1.2 rule 2).
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMFAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5) VALUE "ABCDE".
       01 N PIC 9(2) VALUE 7.
       01 W PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RM-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       RM-PARA.
           DISPLAY "CAUGHT".
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           DISPLAY "START"
           MOVE S(N:1) TO W
           DISPLAY "NOT REACHED"
           STOP RUN.
