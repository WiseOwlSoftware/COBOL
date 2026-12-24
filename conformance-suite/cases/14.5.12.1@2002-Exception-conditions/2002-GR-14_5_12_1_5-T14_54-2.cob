      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_54-2
      *> rules: [2002-GR-14.5.12.1.5-T14.54, 2014-GR-14.6.12.1.5-T14.65]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-8, 2014-A.3-19, 2014-A.3-40, 2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 54 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ORDER-NOT-SUPPORTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RES   PIC X(1) VALUE SPACE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ORD-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-ORDER-NOT-SUPPORTED.
       ORD-ERR-PARA.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           MOVE FUNCTION STANDARD-COMPARE("A" "B" 999)
             TO WS-RES
           DISPLAY "CONTINUED"
           STOP RUN.
