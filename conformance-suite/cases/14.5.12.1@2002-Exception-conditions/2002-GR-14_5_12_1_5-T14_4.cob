      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_4
      *> rules: [2002-GR-14.5.12.1.5-T14.4, 2014-GR-14.6.12.1.5-T14.4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 4 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECARGIMP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ARG-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-IMP.
       ARG-ERR-PARA.
           DISPLAY "ARGUMENT ERROR".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
