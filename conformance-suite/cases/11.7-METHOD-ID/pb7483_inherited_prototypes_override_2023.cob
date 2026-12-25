      *>--- conformance-case
      *> id: pb7483_inherited_prototypes_override_2023
      *> rules: [SR-11.7.3-9, SR-9.3.9-p3, GR-14.1-p2, SR-8.4.6.4-p1, SR-14.9.39.3-12]
      *> accept: {from: 2023}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB7483 - one method-name inherited from two
      *> superclasses whose prototypes differ, and the subclass's own
      *> method of that name. "The interface of a subclass shall always
      *> conform to the interface of the inherited classes"
      *> (§2023:9.3.9): A inherits M from B (RETURNING an X) and from C
      *> (RETURNING a Y), and its own M RETURNING a Z that inherits X
      *> and Y conforms to each (§2023:11.7.3 SR9, rule 5 of
      *> §2023:9.3.8.2.3). Its returning item is described by another
      *> USAGE clause than either's, so no superclass has a method
      *> of its method resolution signature and it is declared without
      *> OVERRIDE (§2023:11.7.3 SR3, SR4 a)). The factories do the
      *> same with F.
      *> §2023:9.3.6: "it is the class of the actual object referenced
      *> at runtime that is used in resolving a method invocation", so
      *> every invocation of M or F below, through a reference of A, B
      *> or C, or through SELF in a method A inherits from B or from C,
      *> binds A's method and DISPLAYs A-M or A-F; its result, a Z, is
      *> an X and a Y, so SAYX and SAYY then run on it. (A, B, C, X, Y
      *> and Z are the classes Q7483A, Q7483B, Q7483C, Q7483X, Q7483Y
      *> and Q7483Z.)
      *> A leg fails when the compiler refuses the program, when the
      *> class A's object or factory type does not load (no output at
      *> all), or when an invocation through B or C runs B's or C's M.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7483X INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAYX.
       PROCEDURE DIVISION.
           DISPLAY "SAYX".
       END METHOD SAYX.
       END OBJECT.
       END CLASS Q7483X.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7483Y INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAYY.
       PROCEDURE DIVISION.
           DISPLAY "SAYY".
       END METHOD SAYY.
       END OBJECT.
       END CLASS Q7483Y.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7483Z INHERITS Q7483X Q7483Y.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7483X
           CLASS Q7483Y.
       END CLASS Q7483Z.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7483B INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS Q7483X.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. F.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R USAGE OBJECT REFERENCE Q7483X.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "B-F"
           INVOKE Q7483X "NEW" RETURNING R.
       END METHOD F.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R USAGE OBJECT REFERENCE Q7483X.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "B-M"
           INVOKE Q7483X "NEW" RETURNING R.
       END METHOD M.
       IDENTIFICATION DIVISION.
       METHOD-ID. VIAB.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  R USAGE OBJECT REFERENCE Q7483X.
       PROCEDURE DIVISION.
           INVOKE SELF "M" RETURNING R
           INVOKE R "SAYX".
       END METHOD VIAB.
       END OBJECT.
       END CLASS Q7483B.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7483C INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS Q7483Y.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. F.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R USAGE OBJECT REFERENCE Q7483Y.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "C-F"
           INVOKE Q7483Y "NEW" RETURNING R.
       END METHOD F.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R USAGE OBJECT REFERENCE Q7483Y.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "C-M"
           INVOKE Q7483Y "NEW" RETURNING R.
       END METHOD M.
       IDENTIFICATION DIVISION.
       METHOD-ID. VIAC.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  R USAGE OBJECT REFERENCE Q7483Y.
       PROCEDURE DIVISION.
           INVOKE SELF "M" RETURNING R
           INVOKE R "SAYY".
       END METHOD VIAC.
       END OBJECT.
       END CLASS Q7483C.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7483A INHERITS Q7483B Q7483C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7483B
           CLASS Q7483C
           CLASS Q7483Z.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. F.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R USAGE OBJECT REFERENCE Q7483Z.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "A-F"
           INVOKE Q7483Z "NEW" RETURNING R.
       END METHOD F.
       IDENTIFICATION DIVISION.
       METHOD-ID. ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R USAGE OBJECT REFERENCE FACTORY OF Q7483A.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF.
       END METHOD ME.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R USAGE OBJECT REFERENCE Q7483Z.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "A-M"
           INVOKE Q7483Z "NEW" RETURNING R.
       END METHOD M.
       END OBJECT.
       END CLASS Q7483A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7483Q.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7483A
           CLASS Q7483B
           CLASS Q7483C
           CLASS Q7483X
           CLASS Q7483Y
           CLASS Q7483Z.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OA USAGE OBJECT REFERENCE Q7483A.
       01  OB USAGE OBJECT REFERENCE Q7483B.
       01  OC USAGE OBJECT REFERENCE Q7483C.
       01  OX USAGE OBJECT REFERENCE Q7483X.
       01  OY USAGE OBJECT REFERENCE Q7483Y.
       01  OZ USAGE OBJECT REFERENCE Q7483Z.
       01  FA USAGE OBJECT REFERENCE FACTORY OF Q7483A.
       01  FB USAGE OBJECT REFERENCE FACTORY OF Q7483B.
       01  FC USAGE OBJECT REFERENCE FACTORY OF Q7483C.
       PROCEDURE DIVISION.
           INVOKE Q7483A "NEW" RETURNING OA
           SET OB TO OA
           SET OC TO OA
           INVOKE OB "M" RETURNING OX
           INVOKE OX "SAYX"
           INVOKE OC "M" RETURNING OY
           INVOKE OY "SAYY"
           INVOKE OA "VIAB"
           INVOKE OA "VIAC"
           INVOKE Q7483A "F" RETURNING OZ
           INVOKE Q7483A "ME" RETURNING FA
           SET FB TO FA
           SET FC TO FA
           INVOKE FB "F" RETURNING OX
           INVOKE FC "F" RETURNING OY
           INVOKE OY "SAYY"
           STOP RUN.
       END PROGRAM PB7483Q.
