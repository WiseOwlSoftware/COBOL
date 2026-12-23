      *>--- conformance-case
      *> id: pb5580-super-through-copy
      *> rules: [GR-8.4.3.8.4-4, GR-16.2.2.1-p1]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> 8.4.3.8.4 GR4: "If object-class-name-1 is specified, the
      *> search for the method shall include only those methods
      *> defined for object-class-name-1." (kb/Work PB5580). P58SC
      *> INHERITS FROM P58SA P58SB, both of which inherit BASE, and
      *> P58SA overrides FactoryObject.
      *> SC-WHO - in P58SC's ASKC, P58SB OF SUPER "FactoryObject"
      *>   searches only P58SB's methods, so it selects BASE's
      *>   FactoryObject (16.2.2.2 GR1: it returns the factory object
      *>   of the class of the object), although the method below
      *>   P58SC in its lineage is P58SA's override; the factory it
      *>   returns creates an object of P58SC.
      *> A-FO / NULL - INVOKE O "FactoryObject" binds P58SA's override
      *>   (P58SC's lineage P58SC P58SA BASE P58SB), which returns NULL.
      *> Fails if the qualified SUPER runs P58SA's override (A-FO and a
      *> NULL factory), or if it cannot reach BASE's method.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5580T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58SC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE P58SC.
       01 O2 USAGE OBJECT REFERENCE P58SC.
       01 F USAGE OBJECT REFERENCE FACTORY OF P58SC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P58SC "NEW" RETURNING O.
           INVOKE O "ASKC" RETURNING F.
           INVOKE F "NEW" RETURNING O2.
           INVOKE O2 "WHO".
           INVOKE O "FactoryObject" RETURNING F.
           IF F = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "NOT NULL"
           END-IF.
           STOP RUN.
       END PROGRAM PB5580T.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58SA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. FactoryObject OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "A-FO".
           SET R TO NULL.
       END METHOD FactoryObject.
       END OBJECT.
       END CLASS P58SA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58SB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS P58SB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58SC INHERITS FROM P58SA P58SB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58SA
           CLASS P58SB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ASKC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           INVOKE P58SB OF SUPER "FactoryObject" RETURNING R.
       END METHOD ASKC.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "SC-WHO".
       END METHOD WHO.
       END OBJECT.
       END CLASS P58SC.
