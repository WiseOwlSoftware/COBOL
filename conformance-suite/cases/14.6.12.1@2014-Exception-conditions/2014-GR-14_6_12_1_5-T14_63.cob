      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_63
      *> rules: [2014-GR-14.6.12.1.5-T14.63]
      *> accept: [2014]
      *> requires: [2014-A.3-19, 2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 63 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ORDER CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RES   PIC X(1) VALUE SPACE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ORD-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-ORDER.
       ORD-ERR-PARA.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           MOVE FUNCTION STANDARD-COMPARE("A" "B" 999)
             TO WS-RES
           DISPLAY "CONTINUED"
           STOP RUN.
