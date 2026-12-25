      *>--- conformance-case
      *> id: 2002-GR-14-p3-legal
      *> rules: [2002-GR-14-p3, 2014-GR-14.1-p2, 2014-GR-14.1-p3,
      *>    2002-GR-14-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14 p3 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: Suite
      *> portability rule: DISPLAY V shows an unedited numeric item
      *> (14.9.11.4 GR 1 leaves its device form to the implementor);
      *> move V to a numeric-edited item and DISPLAY that; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(2).
       PROCEDURE DIVISION RETURNING R.
       END METHOD GETVAL.
       END INTERFACE I1.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I1.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(2).
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R
           EXIT METHOD.
       END METHOD GETVAL.
       END OBJECT.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1
           INTERFACE I1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE I1.
       01 V PIC 9(2).
       01 VE PIC Z9.
       PROCEDURE DIVISION.
           INVOKE C1 "NEW" RETURNING OBJ
           INVOKE OBJ "GETVAL" RETURNING V
           MOVE V TO VE
           DISPLAY VE
           STOP RUN.
       END PROGRAM MAIN.
