      *>--- conformance-case
      *> id: 2002-SR-12_2_7_2-3
      *> rules: [2002-SR-12.2.7.2-3]
      *> accept: [2002, 2014]
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:12.2.7.2 SR3 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 12.2.7.2 SR3 allows EXPANDS in CLIENT, which has no CLASS-ID
      *> USING. But PBOX USING T never declares T in a REPOSITORY of its
      *> own, as 11.2.2 (cited by WiseOwl) requires; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ITEM.
       END CLASS ITEM.
       IDENTIFICATION DIVISION.
       CLASS-ID. PBOX USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "PBOX GREET"
           EXIT METHOD.
       END METHOD GREET.
       END FACTORY.
       END CLASS PBOX.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLIENT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ITEM
           CLASS PBOX
           CLASS IBOX EXPANDS PBOX USING ITEM.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. RUNIT.
       PROCEDURE DIVISION.
           INVOKE IBOX "GREET"
           EXIT METHOD.
       END METHOD RUNIT.
       END FACTORY.
       END CLASS CLIENT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLIENT.
       PROCEDURE DIVISION.
           INVOKE CLIENT "RUNIT"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
