      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_124
      *> rules: [2002-GR-14.5.12.1.5-T14.124,
      *>    2014-GR-14.6.12.1.5-T14.135, 2014-DOC-A.4.13-10,
      *>    GR-14.6.13.1.6-T13.160]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 124 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-VALIDATE-VARYING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALVARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-START PIC 9V9 VALUE 1.5.
       01 WS-REC.
          05 WS-ITEM PIC 9 VALUE 1 OCCURS 3
             VARYING WS-IX FROM WS-START BY 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       VV-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-VARYING.
       VV-PARA.
           DISPLAY "EC-VALIDATE-VARYING RAISED".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           VALIDATE WS-REC
           DISPLAY "NOT RAISED"
           STOP RUN.
