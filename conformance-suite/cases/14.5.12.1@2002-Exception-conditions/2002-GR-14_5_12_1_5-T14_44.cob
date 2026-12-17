      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_44
      *> rules: [2002-GR-14.5.12.1.5-T14.44]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 44 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECOO.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OO-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       OO-PARA.
           DISPLAY "OO EXCEPTION".
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           DISPLAY "NO OO EXCEPTION".
           STOP RUN.
