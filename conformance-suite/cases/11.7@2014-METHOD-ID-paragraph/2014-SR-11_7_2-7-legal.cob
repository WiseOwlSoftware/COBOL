      *>--- conformance-case
      *> id: 2014-SR-11_7_2-7-legal
      *> rules: [2014-SR-11.7.2-7]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.7.2 SR7 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. K1172 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V.
           CONTINUE.
       END METHOD.
       END OBJECT.
       END CLASS K1172.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1727M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1727M.
