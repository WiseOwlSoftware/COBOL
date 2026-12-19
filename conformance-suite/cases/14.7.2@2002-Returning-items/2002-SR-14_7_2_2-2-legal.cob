      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-2-legal
      *> rules: [2002-SR-14.7.2.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.2 SR2 (Returning items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Suite portability rule: never DISPLAY an unedited numeric item.
      *> N PIC 99 is DISPLAYed directly, so its device form is the
      *> implementor's (14.9.11.4 GR1). Route it through PIC Z9; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. MAKE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC 99 VALUE 42.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           INVOKE SELF "NEW" RETURNING R
           INVOKE R "SETV" USING W
           EXIT METHOD.
       END METHOD MAKE.
       END FACTORY.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 99 VALUE 7.
       PROCEDURE DIVISION.
       METHOD-ID. SETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 99.
       PROCEDURE DIVISION USING P.
           MOVE P TO V
           EXIT METHOD.
       END METHOD SETV.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 99.
       PROCEDURE DIVISION RETURNING X.
           MOVE V TO X
           EXIT METHOD.
       END METHOD GETV.
       END OBJECT.
       END CLASS C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE C.
       01 N PIC 99 VALUE 0.
       01 E PIC Z9.
       PROCEDURE DIVISION.
           INVOKE C "MAKE" RETURNING O
           INVOKE O "GETV" RETURNING N
           MOVE N TO E
           DISPLAY E
           STOP RUN.
       END PROGRAM MAIN.
