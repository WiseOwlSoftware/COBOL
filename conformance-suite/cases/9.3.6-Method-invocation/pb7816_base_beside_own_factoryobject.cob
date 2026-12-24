      *>--- conformance-case
      *> id: pb7816_base_beside_own_factoryobject
      *> rules: [2014-GR-9.3.6-L2.2, GR-9.3.6-L2.2]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB7816 - P7816B and P7816N inherit nothing: P7816B
      *> defines an instance method FactoryObject and P7816N a
      *> factory method New, each described as the method of the
      *> standard class BASE is (§2023:16.2). P7816A inherits BASE.
      *> A class that inherits P7816A and one of them has both
      *> methods of the name (§2023:9.3.9), and an invocation binds
      *> the first in the order of its INHERITS clause
      *> (§2023:9.3.6, §2014:9.3.6, §2002:9.3.5).
      *> P7816C inherits P7816A first: BASE's FactoryObject
      *> "determines the class of the object and returns a
      *> reference to the factory object" of it, through a
      *> reference to each class, through a universal one and
      *> through SELF in P7816B. P7816D inherits P7816B first,
      *> whose method displays OWN-FACTORYOBJECT and returns a null
      *> reference, through the same references, a P7816A one
      *> included.
      *> P7816E inherits P7816A before P7816N, so New creates an
      *> object; P7816G the reverse, so P7816N's New runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7816M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P7816A
           CLASS P7816B
           CLASS P7816C
           CLASS P7816D
           CLASS P7816E
           CLASS P7816G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C USAGE OBJECT REFERENCE P7816C.
       01  D USAGE OBJECT REFERENCE P7816D.
       01  B USAGE OBJECT REFERENCE P7816B.
       01  A USAGE OBJECT REFERENCE P7816A.
       01  U USAGE OBJECT REFERENCE.
       01  F USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE P7816C "New" RETURNING C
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
           INVOKE P7816D "New" RETURNING D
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
           INVOKE P7816E "New" RETURNING U
           IF U = NULL
               DISPLAY "E NULL"
           ELSE
               DISPLAY "E OBJECT"
           END-IF
           INVOKE P7816G "New" RETURNING U
           IF U = NULL
               DISPLAY "G NULL"
           ELSE
               DISPLAY "G OBJECT"
           END-IF
           STOP RUN.
       END PROGRAM P7816M.
       IDENTIFICATION DIVISION.
       CLASS-ID. P7816A INHERITS BASE.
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
       END CLASS P7816A.
       IDENTIFICATION DIVISION.
       CLASS-ID. P7816B.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. FactoryObject.
       DATA DIVISION.
       LINKAGE SECTION.
       01  F USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING F.
           DISPLAY "OWN-FACTORYOBJECT"
           SET F TO NULL.
       END METHOD FactoryObject.
       METHOD-ID. VIASELF.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  W USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE SELF "FactoryObject" RETURNING W
           IF W = NULL
               DISPLAY "SELF NULL"
           ELSE
               DISPLAY "SELF FACTORY"
           END-IF.
       END METHOD VIASELF.
       END OBJECT.
       END CLASS P7816B.
       IDENTIFICATION DIVISION.
       CLASS-ID. P7816N.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. New.
       DATA DIVISION.
       LINKAGE SECTION.
       01  O USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING O.
           DISPLAY "OWN-NEW"
           SET O TO NULL.
       END METHOD New.
       END FACTORY.
       END CLASS P7816N.
       IDENTIFICATION DIVISION.
       CLASS-ID. P7816C INHERITS P7816A P7816B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P7816A
           CLASS P7816B.
       END CLASS P7816C.
       IDENTIFICATION DIVISION.
       CLASS-ID. P7816D INHERITS P7816B P7816A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P7816B
           CLASS P7816A.
       END CLASS P7816D.
       IDENTIFICATION DIVISION.
       CLASS-ID. P7816E INHERITS P7816A P7816N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P7816A
           CLASS P7816N.
       END CLASS P7816E.
       IDENTIFICATION DIVISION.
       CLASS-ID. P7816G INHERITS P7816N P7816A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P7816N
           CLASS P7816A.
       END CLASS P7816G.
