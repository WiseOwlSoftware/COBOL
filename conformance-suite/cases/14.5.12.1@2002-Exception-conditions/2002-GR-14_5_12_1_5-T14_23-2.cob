      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_23-2
      *> rules: [2002-GR-14.5.12.1.5-T14.23, 2014-GR-14.6.12.1.5-T14.29,
      *>    GR-14.6.13.1.6-T13.41]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 23 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE EC-FLOW-USE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLOWUSE2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC 9 VALUE 5.
       01 Z PIC 9 VALUE 0.
       01 X PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-PARA.
           DISPLAY "IN SIZE USE"
           COMPUTE X = Y / Z
           DISPLAY "END SIZE USE".
       FU-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-USE.
       FU-PARA.
           DISPLAY "CAUGHT FLOW-USE".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE"
           COMPUTE X = Y / Z
           DISPLAY "AFTER"
           STOP RUN.
