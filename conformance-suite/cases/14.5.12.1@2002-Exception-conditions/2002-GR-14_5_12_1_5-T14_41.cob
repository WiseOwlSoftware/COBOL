      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_41
      *> rules: [2002-GR-14.5.12.1.5-T14.41, 2014-GR-14.6.12.1.5-T14.51,
      *>    GR-14.6.13.1.6-T13.67]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 41 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Table 14: EC-LOCALE-INVALID-PTR Fatal, pointer does
      *> not reference a saved locale; 14.5.12.1.2 GR2: declarative
      *> executed, then run unit terminated abnormally; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-LOCALE-INVALID-PTR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SAVED-LOC USAGE POINTER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BAD-PTR SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-INVALID-PTR.
       BAD-PTR-PARA.
           DISPLAY "INVALID-PTR DECLARATIVE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SET SAVED-LOC TO LOCALE LC_ALL
           SET LOCALE LC_ALL TO SAVED-LOC
           DISPLAY "RESTORED"
           SET SAVED-LOC TO NULL
           SET LOCALE LC_ALL TO SAVED-LOC
           DISPLAY "NOT REACHED"
           STOP RUN.
