      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-5
      *> rules: [2014-SR-12.3.7.2-5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.2 SR5 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CK AS "NOWHERE-EXT".
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "SELF".
       END METHOD WHO.
       METHOD-ID. CW.
       PROCEDURE DIVISION.
           INVOKE CK "WHO".
       END METHOD CW.
       END FACTORY.
       END CLASS CK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PMAIN1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           INVOKE CK "CW"
           STOP RUN.
       END PROGRAM PMAIN1.
