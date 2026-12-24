      *>--- conformance-case
      *> id: pb7812_interface_method_of_other_kind
      *> rules: [2014-GR-9.3.6-L2.6, GR-9.3.6-L2.6,
      *>    2014-GR-9.3.6-L3.4, GR-9.3.6-L3.4, 2014-GR-9.3.6-L4.3,
      *>    GR-9.3.6-L4.3, 2014-GR-9.3.6-p1]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB7812 - an INVOKE through an interface is
      *> resolved in the class of the object (§2023:9.3.6,
      *> §2014:9.3.6). The prototype of R7812I has a PIC X(4)
      *> formal and the M of R7812G, which implements it, a group
      *> formal of 4 characters: the two conform (rule 3 of the
      *> conformance between interfaces compares the clauses of
      *> parameters that are no object reference, and neither has
      *> one that differs), and the match rules tell them apart.
      *> By reference EL, a PIC X(4) item, does not match the group
      *> formal and no other method exists: "otherwise, the
      *> EC-OO-METHOD exception condition is set to exist". By
      *> content EL matches it (it could be moved), and so does GR
      *> by reference: G-M twice.
       >>TURN EC-OO-METHOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7812MN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R7812G
           INTERFACE R7812I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EL PIC X(4) VALUE "ELEM".
       01  GR.
           05  GR1 PIC X(4) VALUE "GRUP".
       01  I USAGE OBJECT REFERENCE R7812I.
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
           INVOKE R7812G "NEW" RETURNING I.
           INVOKE I "M" USING EL.
           DISPLAY "AFTER-REFERENCE".
           INVOKE I "M" USING BY CONTENT EL.
           DISPLAY "AFTER-CONTENT".
           INVOKE I "M" USING GR.
           STOP RUN.
       END PROGRAM R7812MN.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. R7812I.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
       END METHOD M.
       END INTERFACE R7812I.
       IDENTIFICATION DIVISION.
       CLASS-ID. R7812G INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE R7812I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS R7812I.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P.
           05  P1 PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "G-M".
       END METHOD M.
       END OBJECT.
       END CLASS R7812G.
