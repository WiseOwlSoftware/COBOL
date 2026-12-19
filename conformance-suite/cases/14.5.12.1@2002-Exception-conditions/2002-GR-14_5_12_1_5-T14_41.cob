      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_41
      *> rules: [2002-GR-14.5.12.1.5-T14.41]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 41 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WEAK: EC-LOCALE-INVALID-PTR | Fatal | Pointer does not
      *> reference a saved locale. The test restores only a valid saved
      *> locale, so the rule's exception is never raised; by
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
           SET LOCALE LC_ALL FROM SAVED-LOC
           DISPLAY "RESTORED"
           SET SAVED-LOC TO NULL
           SET LOCALE LC_ALL FROM SAVED-LOC
           DISPLAY "NOT REACHED"
           STOP RUN.
