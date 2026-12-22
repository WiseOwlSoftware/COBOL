      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-2
      *> rules: [2014-SR-12.3.7.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.2 SR2 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S021FN AS "S021EXT".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "NAT" TO R.
       END FUNCTION S021FN.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021CL AS "S021CLX" INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS S021CL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K AS N"S021CLX"
           FUNCTION F AS N"S021EXT".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE K.
       PROCEDURE DIVISION.
           INVOKE K "NEW" RETURNING O
           DISPLAY FUNCTION F
           STOP RUN.
       END PROGRAM S021N.
