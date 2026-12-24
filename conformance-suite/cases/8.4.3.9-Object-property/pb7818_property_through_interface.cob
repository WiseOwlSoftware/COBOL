      *>--- conformance-case
      *> id: pb7818_property_through_interface
      *> rules: [2014-GR-8.4.2.9.3-2, GR-8.4.3.9.4-2,
      *>    2014-GR-9.3.6-L3.3, GR-9.3.6-L3.3]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB7818 - an object property used as a receiving
      *> item is "assigned as though the associated set property
      *> method were invoked", so the method resolution rules
      *> decide it. The prototypes of P7818I describe V as PIC
      *> X(4), and the accessors of P7818C, which implements it, as
      *> a group of 4 characters: the two conform. temp-2 has the
      *> description of the prototype's parameter, and is passed by
      *> reference.
      *> The get method matches: its value could be moved to temp-1
      *> (GETG). The set method does not: match rule 3 e) asks the
      *> same PICTURE and USAGE clauses, which a group has not, so
      *> EC-OO-METHOD is set to exist. The compiler warns of it
      *> with COBOL9508.
       >>TURN EC-OO-METHOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7818MN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P7818C
           INTERFACE P7818I
           PROPERTY V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  I USAGE OBJECT REFERENCE P7818I.
       01  EL PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE P7818C "NEW" RETURNING I
           MOVE V OF I TO EL
           DISPLAY EL
           MOVE "WXYZ" TO V OF I.
           STOP RUN.
       END PROGRAM P7818MN.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. P7818I.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY V.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION RETURNING P.
       END METHOD.
       METHOD-ID. SET PROPERTY V.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
       END METHOD.
       END INTERFACE P7818I.
       IDENTIFICATION DIVISION.
       CLASS-ID. P7818C INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE P7818I
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS P7818I.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY V.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P.
           05  P1 PIC X(4).
       PROCEDURE DIVISION RETURNING P.
           MOVE "GETG" TO P.
       END METHOD.
       METHOD-ID. SET PROPERTY V.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P.
           05  P1 PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "SETG " P.
       END METHOD.
       END OBJECT.
       END CLASS P7818C.
