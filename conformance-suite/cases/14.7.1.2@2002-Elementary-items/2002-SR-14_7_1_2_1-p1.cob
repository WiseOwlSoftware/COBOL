      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_1-p1
      *> rules: [2002-SR-14.7.1.2.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.1 p1 (Elementary items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 14.8.4.2 SR11: a BY REFERENCE identifier in a Format 1 CALL
      *> 'shall be neither ... nor a data item of class object or
      *> pointer'. Only a program-prototype CALL may pass it; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REF USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET WS-REF TO NULL
           CALL SUBPRG USING BY REFERENCE WS-REF
           IF WS-REF = NULL
               DISPLAY "MAIN STILL NULL"
           ELSE
               DISPLAY "MAIN NOT NULL"
           END-IF
           STOP RUN.
       END PROGRAM MAINPRG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPRG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-REF USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING BY REFERENCE LS-REF.
           IF LS-REF = NULL
               DISPLAY "SUB GOT NULL"
           ELSE
               DISPLAY "SUB GOT OBJECT"
           END-IF
           GOBACK.
       END PROGRAM SUBPRG.
