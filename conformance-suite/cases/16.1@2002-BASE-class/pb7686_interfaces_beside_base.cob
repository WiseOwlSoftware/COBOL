      *>--- conformance-case
      *> id: pb7686_interfaces_beside_base
      *> rules: [2002-GR-16.1-p1, 2002-GR-11.7.3-2, 2002-GR-9.3.10-p1,
      *>    2014-GR-16.2-p1, FMT-11.8.2, GR-11.8.4-2, GR-9.3.10-p1,
      *>    GR-16.2-p1, SR-11.8.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB7686. The interface BaseInterface (§2002:16.1) used
      *> as any other interface: WIDER inherits it (§2002:9.3.10), OWN
      *> implements WIDER with its own FactoryObject, and DER
      *> implements BaseInterface and MINE, whose method FactoryObject
      *> is the one DER inherits from BASE.
      *>
      *> Derived. MINE and BaseInterface each find BASE's
      *> FactoryObject in DER, which returns DER's factory object. OWN
      *> implements BaseInterface through WIDER (§2002:11.7.3 GR2b);
      *> its override runs through B and returns NULL.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WIDER INHERITS FROM BaseInterface.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE BaseInterface.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       END METHOD SHOW.
       END INTERFACE WIDER.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. MINE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. FactoryObject.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING F.
       END METHOD FactoryObject.
       END INTERFACE MINE.
       IDENTIFICATION DIVISION.
       CLASS-ID. OWN INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE WIDER.
       OBJECT. IMPLEMENTS WIDER.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "OWN SHOW".
       END METHOD SHOW.
       IDENTIFICATION DIVISION.
       METHOD-ID. FactoryObject OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING F.
           DISPLAY "OWN FACTORYOBJECT"
           SET F TO NULL.
       END METHOD FactoryObject.
       END OBJECT.
       END CLASS OWN.
       IDENTIFICATION DIVISION.
       CLASS-ID. DER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE BaseInterface
           INTERFACE MINE.
       OBJECT. IMPLEMENTS MINE BaseInterface.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS DER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OWN CLASS DER
           INTERFACE WIDER INTERFACE MINE
           INTERFACE BaseInterface.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE OBJECT REFERENCE BaseInterface.
       01 M USAGE OBJECT REFERENCE MINE.
       01 D USAGE OBJECT REFERENCE DER.
       01 N USAGE OBJECT REFERENCE OWN.
       01 W USAGE OBJECT REFERENCE WIDER.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE DER "New" RETURNING D
           SET M TO D
           SET B TO D
           INVOKE M "FactoryObject" RETURNING U
           IF U NOT = NULL DISPLAY "DER FACTORY" END-IF
           INVOKE B "FactoryObject" RETURNING U
           IF U NOT = NULL DISPLAY "DER FACTORY" END-IF
           INVOKE OWN "New" RETURNING N
           SET W TO N
           SET B TO W
           INVOKE W "SHOW"
           INVOKE B "FactoryObject" RETURNING U
           IF U = NULL DISPLAY "NONE" END-IF
           STOP RUN.
       END PROGRAM BMAIN.
