      *>--- conformance-case
      *> id: 2014-GR-14_9_35_3-9
      *> rules: [2014-GR-14.9.35.3-9, 2014-GR-14.9.35.3-10,
      *>    2002-GR-14.8.35.3-8, 2002-GR-14.8.35.3-9, GR-14.9.39.4-9,
      *>    GR-14.9.39.4-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.3 GR9 and GR10 (§2002:14.8.35.3 GR8 and GR9,
      *> §2023:14.9.39.4 GR9 and GR10): the reference "is placed into
      *> each data item referenced by identifier-3 in the order
      *> specified". The receivers are object properties, whose set
      *> methods show when each is stored: an object reference goes to
      *> RIGHTREF and then LEFTREF, a factory object to LEFTREF and then
      *> RIGHTREF, as each statement writes them.
      *> Fails if the receivers are stored from right to left.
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
