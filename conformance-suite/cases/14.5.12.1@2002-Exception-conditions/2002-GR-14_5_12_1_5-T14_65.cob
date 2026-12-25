      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_65
      *> rules: [2002-GR-14.5.12.1.5-T14.65, 2014-GR-14.6.12.1.5-T14.76,
      *>    GR-14.6.13.1.6-T13.101, 2002-GR-14.8.4.3-3]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 65 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-PROGRAM-PTR-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRNULL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-PTR-NULL.
       D1-P.
           DISPLAY "EXCEPTION RAISED".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           SET PP TO NULL
           DISPLAY "BEFORE CALL"
           CALL PP
           DISPLAY "AFTER CALL"
           STOP RUN.
