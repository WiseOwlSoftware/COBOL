      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-1-2
      *> rules: [2014-SR-12.3.7.2-1]
      *> accept: [2014]
      *> requires: [2014-A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.2 SR1 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. S021A.
       END CLASS S021A.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021B.
       END CLASS S021B.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021HOLD USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ELEM.
       END CLASS S021HOLD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021X.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S021A
           CLASS S021B
           CLASS S021HOLD
           CLASS S021H EXPANDS S021HOLD USING S021A
           CLASS S021H EXPANDS S021HOLD USING S021A.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM S021X.
