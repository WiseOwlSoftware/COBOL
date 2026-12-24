      *>--- conformance-case
      *> id: 2014-GR-9_3_13-p2
      *> rules: [2014-GR-9.3.13-p2]
      *> accept: [2014]
      *> requires: [2014-A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.3.13 p2 (Objects). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r31 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       INTERFACE-ID. IGEN USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       PROCEDURE DIVISION.
       METHOD-ID. GETT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R OBJECT REFERENCE T.
       PROCEDURE DIVISION RETURNING R.
       END METHOD GETT.
       END INTERFACE IGEN.
       CLASS-ID. A1 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. HI.
       PROCEDURE DIVISION.
           DISPLAY "HI A1".
       END METHOD HI.
       END OBJECT.
       END CLASS A1.
       INTERFACE-ID. ISUB INHERITS IGA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS A1
           INTERFACE IGEN
           INTERFACE IGA EXPANDS IGEN USING A1.
       PROCEDURE DIVISION.
       METHOD-ID. MORE.
       PROCEDURE DIVISION.
       END METHOD MORE.
       END INTERFACE ISUB.
       CLASS-ID. K INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS A1
           INTERFACE ISUB.
       OBJECT. IMPLEMENTS ISUB.
       PROCEDURE DIVISION.
       METHOD-ID. GETT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R OBJECT REFERENCE A1.
       PROCEDURE DIVISION RETURNING R.
           INVOKE A1 "NEW" RETURNING R.
       END METHOD GETT.
       METHOD-ID. MORE.
       PROCEDURE DIVISION.
           DISPLAY "MORE".
       END METHOD MORE.
       END OBJECT.
       END CLASS K.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS A1
           CLASS K
           INTERFACE IGEN
           INTERFACE ISUB
           INTERFACE IGA EXPANDS IGEN USING A1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O OBJECT REFERENCE ISUB.
       01 G OBJECT REFERENCE IGA.
       01 A OBJECT REFERENCE A1.
       PROCEDURE DIVISION.
           INVOKE K "NEW" RETURNING O
           INVOKE O "MORE"
           SET G TO O
           INVOKE G "GETT" RETURNING A
           INVOKE A "HI"
           STOP RUN.
       END PROGRAM MAINP.
