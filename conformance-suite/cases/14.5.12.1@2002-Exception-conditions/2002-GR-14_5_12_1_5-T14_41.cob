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
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-LOCALE-INVALID-PTR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SAVED-LOC USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SAVED-LOC TO NULL
           SET SAVED-LOC TO LOCALE LC_ALL
           IF SAVED-LOC NOT = NULL
               DISPLAY "SAVED"
           ELSE
               DISPLAY "NOT SAVED"
           END-IF
           SET LOCALE LC_ALL FROM SAVED-LOC
           DISPLAY "RESTORED"
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "NO EXCEPTION"
           ELSE
               DISPLAY FUNCTION EXCEPTION-STATUS
           END-IF
           STOP RUN.
