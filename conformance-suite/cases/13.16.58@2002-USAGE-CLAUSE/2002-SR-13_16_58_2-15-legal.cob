      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-15-legal
      *> rules: [2002-SR-13.16.58.2-15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR15 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Suite portability rule: DISPLAY of an unedited numeric item
      *> (VAL PIC 9) is forbidden. Its device form is the implementor's
      *> (14.9.11.4 GR1). Make VAL alphanumeric; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. THING INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS THING.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING OBJ.
           INVOKE SELF "New" RETURNING OBJ
           DISPLAY "CREATED"
           EXIT METHOD.
       END METHOD MAKE.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VAL PIC X VALUE "7".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "VALUE " VAL
           EXIT METHOD.
       END METHOD SHOW.
       END OBJECT.
       END CLASS THING.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS THING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE OBJECT REFERENCE THING.
       PROCEDURE DIVISION.
           INVOKE THING "MAKE" RETURNING T
           INVOKE T "SHOW"
           STOP RUN.
       END PROGRAM MAINPROG.
