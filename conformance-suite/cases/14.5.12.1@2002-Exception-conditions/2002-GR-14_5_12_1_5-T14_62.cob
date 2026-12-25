      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_62
      *> rules: [2002-GR-14.5.12.1.5-T14.62, 2014-GR-14.9.5.3-5,
      *>    2014-GR-14.6.12.1.5-T14.73, 2002-GR-14.8.5.3-5]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 62 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-PROGRAM-CANCEL-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE".
           CALL "SUBP".
           DISPLAY "AFTER".
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CA-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-CANCEL-ACTIVE.
       CA-PARA.
           DISPLAY "CANCEL-ACTIVE".
       END DECLARATIVES.
       S-MAIN SECTION.
       S-MAIN-PARA.
           CANCEL "MAINP".
           DISPLAY "NOT-RAISED".
           GOBACK.
       END PROGRAM SUBP.
