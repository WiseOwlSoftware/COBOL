      *>--- conformance-case
      *> id: pb7810_search_levels_and_factory
      *> rules: [2014-GR-9.3.6-1, GR-9.3.6-1, 2014-GR-9.3.6-L2.1,
      *>    GR-9.3.6-L2.1, 2014-GR-9.3.6-L2.2, GR-9.3.6-L2.2,
      *>    2014-GR-9.3.6-L2.4, GR-9.3.6-L2.4, 2014-GR-9.3.6-L4.3,
      *>    GR-9.3.6-L4.3, 2014-GR-9.3.6-p8, 2014-GR-9.3.6-p9,
      *>    2014-GR-9.3.6-p4, GR-9.3.6-p8, GR-9.3.6-p9]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB7810 - the search of §2023:9.3.6 and §2014:9.3.6
      *> through several levels, "each inherited class upward in
      *> the hierarchy of inheritance", and for a factory object.
      *> A diamond: Q2T has M with a PIC X(4) formal (T-M), Q2L and
      *> Q2R inherit it, and Q2R declares its own M with a group
      *> formal (R-M), without OVERRIDE. Q2B1 inherits Q2L Q2R, so
      *> its classes are inspected in the order Q2L, Q2T, Q2R; Q2B2
      *> inherits Q2R Q2L, in the order Q2R, Q2T, Q2L. The exact
      *> match is bound wherever it is (EL: T-M, GR: R-M); EJ
      *> (JUSTIFIED) by content matches both and neither exactly,
      *> so Q2B1 answers T-M and Q2B2 R-M. A Q2T reference that
      *> holds a Q2B2 answers as Q2B2. Q2V's M OVERRIDE has the
      *> signature of Q2T's, so it is bound in its place and R-M
      *> stays reachable.
      *> An inline invocation resolves as an INVOKE does: Q2PN
      *> inherits Q2P (group formal, P-R) and Q2N (PIC X(4) formal,
      *> N-R); the literal "ABCD" is an item of the implied
      *> PICTURE X(4) (§2023:13.16.3 SR9), an exact match of N-R's.
      *> "if the identified object is a factory object, the method
      *> invocation will resolve to a factory method": Q2FA
      *> inherits Q2FE Q2FG and Q2FB the reverse, invoked by
      *> class-name, through a universal reference to the factory
      *> and through a Q2FE factory reference.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q2T INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "T-M".
       END METHOD M.
       END OBJECT.
       END CLASS Q2T.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q2L INHERITS Q2T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q2T.
       END CLASS Q2L.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q2R INHERITS Q2T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q2T.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P.
           05  P1 PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "R-M".
       END METHOD M.
       END OBJECT.
       END CLASS Q2R.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q2B1 INHERITS Q2L Q2R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q2L
           CLASS Q2R.
       END CLASS Q2B1.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q2B2 INHERITS Q2R Q2L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q2R
           CLASS Q2L.
       END CLASS Q2B2.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q2V INHERITS Q2B1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q2B1.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "V-M".
       END METHOD M.
       END OBJECT.
       END CLASS Q2V.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q2P INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. R.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P.
           05  P1 PIC X(4).
       01  Q PIC X(8).
       PROCEDURE DIVISION USING P RETURNING Q.
           MOVE "P-R" TO Q.
       END METHOD R.
       END OBJECT.
       END CLASS Q2P.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q2N INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. R.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       01  Q PIC X(8).
       PROCEDURE DIVISION USING P RETURNING Q.
           MOVE "N-R" TO Q.
       END METHOD R.
       END OBJECT.
       END CLASS Q2N.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q2PN INHERITS Q2P Q2N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q2P
           CLASS Q2N.
       END CLASS Q2PN.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q2FE INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "FE-M".
       END METHOD M.
       END FACTORY.
       END CLASS Q2FE.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q2FG INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P.
           05  P1 PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "FG-M".
       END METHOD M.
       END FACTORY.
       END CLASS Q2FG.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q2FA INHERITS Q2FE Q2FG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q2FE
           CLASS Q2FG.
       END CLASS Q2FA.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q2FB INHERITS Q2FG Q2FE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q2FG
           CLASS Q2FE.
       END CLASS Q2FB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBQ2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q2T
           CLASS Q2L
           CLASS Q2R
           CLASS Q2B1
           CLASS Q2B2
           CLASS Q2V
           CLASS Q2P
           CLASS Q2N
           CLASS Q2PN
           CLASS Q2FE
           CLASS Q2FG
           CLASS Q2FA
           CLASS Q2FB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EL PIC X(4) VALUE "ELEM".
       01  EJ PIC X(4) JUSTIFIED VALUE "JUST".
       01  GR.
           05  GR1 PIC X(4) VALUE "GRUP".
       01  U USAGE OBJECT REFERENCE.
       01  OT USAGE OBJECT REFERENCE Q2T.
       01  OR1 USAGE OBJECT REFERENCE Q2R.
       01  O1 USAGE OBJECT REFERENCE Q2B1.
       01  O2 USAGE OBJECT REFERENCE Q2B2.
       01  W PIC X(8).
       01  OPN USAGE OBJECT REFERENCE Q2PN.
       01  FT USAGE OBJECT REFERENCE FACTORY OF Q2FE.
       PROCEDURE DIVISION.
           INVOKE Q2B1 "NEW" RETURNING O1
           INVOKE Q2B2 "NEW" RETURNING O2
           DISPLAY "B1"
           INVOKE O1 "M" USING EL
           INVOKE O1 "M" USING GR
           INVOKE O1 "M" USING BY CONTENT EL
           INVOKE O1 "M" USING BY CONTENT GR
           INVOKE O1 "M" USING BY CONTENT EJ
           DISPLAY "B2"
           INVOKE O2 "M" USING EL
           INVOKE O2 "M" USING GR
           INVOKE O2 "M" USING BY CONTENT EL
           INVOKE O2 "M" USING BY CONTENT GR
           INVOKE O2 "M" USING BY CONTENT EJ
           DISPLAY "T REF"
           SET OT TO O2
           INVOKE OT "M" USING EL
           INVOKE OT "M" USING GR
           INVOKE OT "M" USING BY CONTENT EL
           INVOKE OT "M" USING BY CONTENT GR
           INVOKE OT "M" USING BY CONTENT EJ
           DISPLAY "V"
           INVOKE Q2V "NEW" RETURNING O1
           INVOKE O1 "M" USING EL
           INVOKE O1 "M" USING GR
           INVOKE O1 "M" USING BY CONTENT EL
           INVOKE O1 "M" USING BY CONTENT GR
           INVOKE O1 "M" USING BY CONTENT EJ
           SET U TO O1
           INVOKE U "M" USING EL
           INVOKE U "M" USING GR
           DISPLAY "INLINE"
           INVOKE Q2PN "NEW" RETURNING OPN
           MOVE OPN :: "R" (EL) TO W
           DISPLAY W
           MOVE OPN :: "R" (GR) TO W
           DISPLAY W
           MOVE OPN :: "R" ("ABCD") TO W
           DISPLAY W
           DISPLAY "FACTORY"
           INVOKE Q2FA "M" USING EL
           INVOKE Q2FA "M" USING GR
           INVOKE Q2FA "M" USING BY CONTENT EL
           INVOKE Q2FA "M" USING BY CONTENT GR
           INVOKE Q2FA "M" USING BY CONTENT EJ
           INVOKE Q2FB "M" USING EL
           INVOKE Q2FB "M" USING GR
           INVOKE Q2FB "M" USING BY CONTENT EL
           INVOKE Q2FB "M" USING BY CONTENT GR
           INVOKE Q2FB "M" USING BY CONTENT EJ
           DISPLAY "FACTORY REF"
           INVOKE Q2FB "NEW" RETURNING U
           INVOKE U "FactoryObject" RETURNING U
           INVOKE U "M" USING EL
           INVOKE U "M" USING GR
           SET FT TO U AS FACTORY OF Q2FE
           INVOKE FT "M" USING EL
           INVOKE FT "M" USING GR
           INVOKE FT "M" USING BY CONTENT EL
           INVOKE FT "M" USING BY CONTENT GR
           INVOKE FT "M" USING BY CONTENT EJ

           STOP RUN.
       END PROGRAM PBQ2.
