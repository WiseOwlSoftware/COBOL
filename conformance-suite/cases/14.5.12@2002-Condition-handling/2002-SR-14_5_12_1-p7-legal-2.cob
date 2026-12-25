      *>--- conformance-case
      *> id: 2002-SR-14_5_12_1-p7-legal-2
      *> rules: [2002-SR-14.5.12.1-p7, 2014-GR-14.6.12.1.3-p1,
      *>    2014-SR-14.6.12.1-p7]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1 p7 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USRNT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       USER-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-NOTURN.
       USER-ERR-PARA.
           DISPLAY "IN HANDLER".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE RAISE"
           RAISE EXCEPTION EC-USER-NOTURN
           DISPLAY "AFTER RAISE"
           STOP RUN.
