      *>--- conformance-case
      *> id: pb7816_base_beside_imported_factoryobject
      *> rules: [2014-GR-9.3.6-L2.2, GR-9.3.6-L2.2]
      *> accept: {from: 2002}
      *> files: [pb7816_root_classes_lib.cbl]
      *> build: ["pb7816_root_classes_lib.cbl > Q7816LIB", "{self}"]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7816 - pb7816_base_beside_own_factoryobject with
      *> the classes that inherit nothing in a module of their own,
      *> compiled before any class inherits them beside BASE: their
      *> FactoryObject and New have the member of BASE's methods
      *> whatever the module holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q7816M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7816A
           CLASS Q7816B
           CLASS Q7816C
           CLASS Q7816D
           CLASS Q7816E
           CLASS Q7816G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C USAGE OBJECT REFERENCE Q7816C.
       01  D USAGE OBJECT REFERENCE Q7816D.
       01  B USAGE OBJECT REFERENCE Q7816B.
       01  A USAGE OBJECT REFERENCE Q7816A.
       01  U USAGE OBJECT REFERENCE.
       01  F USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE Q7816C "New" RETURNING C
           INVOKE C "FactoryObject" RETURNING F
           IF F = NULL
               DISPLAY "C C NULL"
           ELSE
               DISPLAY "C C FACTORY"
           END-IF
           SET B TO C
           INVOKE B "FactoryObject" RETURNING F
           IF F = NULL
               DISPLAY "C B NULL"
           ELSE
               DISPLAY "C B FACTORY"
           END-IF
           SET A TO C
           INVOKE A "FactoryObject" RETURNING F
           IF F = NULL
               DISPLAY "C A NULL"
           ELSE
               DISPLAY "C A FACTORY"
           END-IF
           SET U TO C
           INVOKE U "FactoryObject" RETURNING F
           IF F = NULL
               DISPLAY "C U NULL"
           ELSE
               DISPLAY "C U FACTORY"
           END-IF
           INVOKE C "VIASELF"
           INVOKE C "WHO"
           INVOKE Q7816D "New" RETURNING D
           INVOKE D "FactoryObject" RETURNING F
           IF F = NULL
               DISPLAY "D D NULL"
           ELSE
               DISPLAY "D D FACTORY"
           END-IF
           SET B TO D
           INVOKE B "FactoryObject" RETURNING F
           IF F = NULL
               DISPLAY "D B NULL"
           ELSE
               DISPLAY "D B FACTORY"
           END-IF
           SET A TO D
           INVOKE A "FactoryObject" RETURNING F
           IF F = NULL
               DISPLAY "D A NULL"
           ELSE
               DISPLAY "D A FACTORY"
           END-IF
           SET U TO D
           INVOKE U "FactoryObject" RETURNING F
           IF F = NULL
               DISPLAY "D U NULL"
           ELSE
               DISPLAY "D U FACTORY"
           END-IF
           INVOKE D "VIASELF"
           INVOKE D "WHO"
           INVOKE Q7816E "New" RETURNING U
           IF U = NULL
               DISPLAY "E NULL"
           ELSE
               DISPLAY "E OBJECT"
           END-IF
           INVOKE Q7816G "New" RETURNING U
           IF U = NULL
               DISPLAY "G NULL"
           ELSE
               DISPLAY "G OBJECT"
           END-IF
           STOP RUN.
       END PROGRAM Q7816M.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7816A INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "WHO-A".
       END METHOD WHO.
       END OBJECT.
       END CLASS Q7816A.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7816C INHERITS Q7816A Q7816B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7816A
           CLASS Q7816B.
       END CLASS Q7816C.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7816D INHERITS Q7816B Q7816A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7816B
           CLASS Q7816A.
       END CLASS Q7816D.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7816E INHERITS Q7816A Q7816N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7816A
           CLASS Q7816N.
       END CLASS Q7816E.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7816G INHERITS Q7816N Q7816A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7816N
           CLASS Q7816A.
       END CLASS Q7816G.
