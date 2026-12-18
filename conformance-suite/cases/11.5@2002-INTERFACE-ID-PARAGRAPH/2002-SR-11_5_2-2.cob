      *>--- conformance-case
      *> id: 2002-SR-11_5_2-2
      *> rules: [2002-SR-11.5.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.5.2 SR2 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. BaseIntf.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Greet.
       PROCEDURE DIVISION.
       END METHOD Greet.
       END INTERFACE BaseIntf.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. DerivedIntf INHERITS FROM BaseIntf.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE BaseIntf.
       PROCEDURE DIVISION.
       END INTERFACE DerivedIntf.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MainProg.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE DerivedIntf.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REF USAGE OBJECT REFERENCE DerivedIntf.
       PROCEDURE DIVISION.
           SET WS-REF TO NULL
           IF WS-REF = NULL
               DISPLAY "REF IS NULL"
           END-IF
           DISPLAY "INTERFACES OK"
           STOP RUN.
       END PROGRAM MainProg.
