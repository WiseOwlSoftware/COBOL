      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_51
      *> rules: [2002-GR-14.5.12.1.5-T14.51]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 51 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ACLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS ACLS.
       >>TURN EC-OO-UNIVERSAL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECOOUNI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U-REF USAGE OBJECT REFERENCE.
       01 T-REF USAGE OBJECT REFERENCE ACLS.
       01 WS-STAT PIC X(31).
       PROCEDURE DIVISION.
           INVOKE ACLS "NEW" RETURNING U-REF
           SET T-REF TO U-REF
           MOVE FUNCTION EXCEPTION-STATUS TO WS-STAT
           IF WS-STAT = SPACES
               DISPLAY "NO EXCEPTION"
           ELSE
               DISPLAY "EXCEPTION RAISED"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM ECOOUNI.
