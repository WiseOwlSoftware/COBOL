      *>--- conformance-case
      *> id: 2014-GR-14_9_35_3-9
      *> rules: [2014-GR-14.9.35.3-9, 2014-GR-14.9.35.3-10]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.3 GR9; §2014:14.9.35.3 GR10 (SET statement). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR9ORD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS KEEPER
           CLASS THING
           CLASS BASE
           PROPERTY LEFTREF
           PROPERTY RIGHTREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K USAGE OBJECT REFERENCE KEEPER.
       01 A USAGE OBJECT REFERENCE THING.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE KEEPER "NEW" RETURNING K
           INVOKE THING "NEW" RETURNING A
           SET RIGHTREF OF K LEFTREF OF K TO A
           DISPLAY "--"
           SET LEFTREF OF K RIGHTREF OF K TO THING
           STOP RUN.
       END PROGRAM GR9ORD.
       IDENTIFICATION DIVISION.
       CLASS-ID. THING INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS THING.
       IDENTIFICATION DIVISION.
       CLASS-ID. KEEPER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SET PROPERTY LEFTREF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING V.
           DISPLAY "LEFT".
       END METHOD.
       METHOD-ID. SET PROPERTY RIGHTREF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING V.
           DISPLAY "RIGHT".
       END METHOD.
       END OBJECT.
       END CLASS KEEPER.
