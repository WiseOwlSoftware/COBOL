      *>--- conformance-case
      *> id: pb7810_search_two_superclasses
      *> rules: [2014-GR-9.3.6-L2.1, GR-9.3.6-L2.1,
      *>    2014-GR-9.3.6-L2.2, GR-9.3.6-L2.2, 2014-GR-9.3.6-L2.3,
      *>    GR-9.3.6-L2.3, 2014-GR-9.3.6-L2.4, GR-9.3.6-L2.4,
      *>    2014-GR-9.3.6-L4.1, GR-9.3.6-L4.1, 2014-GR-9.3.6-L4.3,
      *>    GR-9.3.6-L4.3, 2014-GR-9.3.6-p8, 2014-GR-9.3.6-p9,
      *>    GR-9.3.6-p8, GR-9.3.6-p9]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB7810 - §2023:9.3.6 and §2014:9.3.6 resolve a
      *> method in steps: 1) the class of the object, if its method
      *> "is an exact match"; 2) "otherwise, each inherited class
      *> upward in the hierarchy of inheritance is inspected in the
      *> order in which the hierarchy is specified in the INHERITS
      *> clause" for an exact match; 3) and 4) the same two for a
      *> method that matches.
      *> Q1E has M with a PIC X(4) formal (it displays E-M), Q1G
      *> has M with a group formal of the same length (G-M). Q1EG
      *> inherits Q1E then Q1G, Q1GE the reverse, and Q1D inherits
      *> Q1G and declares its own M with a PIC X(4) formal (D-M),
      *> without OVERRIDE: another method resolution signature (SR4
      *> a)). Q1DD inherits Q1D.
      *> "All parameters passed by reference are exact matches",
      *> and match rule 3 e) asks the same clauses, so by reference
      *> EL (PIC X(4)) binds the PIC X(4) method and GR (a group)
      *> the group's, in either order. By content the same two are
      *> exact matches of the same methods. EJ (JUSTIFIED) by
      *> content matches both and neither exactly, so the first
      *> class in the INHERITS order is bound; on a Q1D it matches
      *> Q1D's own M and the inherited one of Q1G, neither exactly,
      *> and step 3 takes the class of the object first (a search of
      *> the inherited classes before it: G-M). "ABCD" is
      *> "equivalent to a data item with no PICTURE clause and a
      *> VALUE clause that specifies that literal", an elementary
      *> item of the implied PICTURE X(4) (§2023:13.16.3 SR9): the
      *> PIC X(4) method, in either order.
      *> "It is the class of the actual object referenced at
      *> runtime that is used in resolving a method invocation":
      *> the Q1G reference that holds a Q1D, a Q1DD or a Q1GE, and
      *> SELF in Q1G's VIAG, bind what the object's class binds.
      *> SUPER in Q1D searches from Q1G. A universal INVOKE passes
      *> every argument by reference and binds the same methods. A
      *> search by name alone answers E-M for each line of EG.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q1E INHERITS BASE.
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
           DISPLAY "E-M".
       END METHOD M.
       END OBJECT.
       END CLASS Q1E.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q1G INHERITS BASE.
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
       01  P.
           05  P1 PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "G-M".
       END METHOD M.
       METHOD-ID. VIAG.
       DATA DIVISION.
       LINKAGE SECTION.
       01  EL PIC X(4).
       01  GR.
           05  GR1 PIC X(4).
       PROCEDURE DIVISION USING EL GR.
           INVOKE SELF "M" USING BY CONTENT EL
           INVOKE SELF "M" USING BY CONTENT GR.
       END METHOD VIAG.
       END OBJECT.
       END CLASS Q1G.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q1EG INHERITS Q1E Q1G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q1E
           CLASS Q1G.
       END CLASS Q1EG.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q1GE INHERITS Q1G Q1E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q1G
           CLASS Q1E.
       END CLASS Q1GE.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q1D INHERITS Q1G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q1G.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "D-M".
       END METHOD M.
       METHOD-ID. VIAS.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  EL PIC X(4) VALUE "ELEM".
       PROCEDURE DIVISION.
           INVOKE SUPER "M" USING BY CONTENT EL
           INVOKE SELF "M" USING BY CONTENT EL.
       END METHOD VIAS.
       END OBJECT.
       END CLASS Q1D.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q1DD INHERITS Q1D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q1D.
       END CLASS Q1DD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBQ1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q1E
           CLASS Q1G
           CLASS Q1EG
           CLASS Q1GE
           CLASS Q1D
           CLASS Q1DD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EL PIC X(4) VALUE "ELEM".
       01  EJ PIC X(4) JUSTIFIED VALUE "JUST".
       01  GR.
           05  GR1 PIC X(4) VALUE "GRUP".
       01  U USAGE OBJECT REFERENCE.
       01  OEG USAGE OBJECT REFERENCE Q1EG.
       01  OGE USAGE OBJECT REFERENCE Q1GE.
       01  OG USAGE OBJECT REFERENCE Q1G.
       01  OE USAGE OBJECT REFERENCE Q1E.
       01  OD USAGE OBJECT REFERENCE Q1D.
       PROCEDURE DIVISION.
           INVOKE Q1EG "NEW" RETURNING OEG
           INVOKE Q1GE "NEW" RETURNING OGE
           INVOKE Q1D "NEW" RETURNING OD
           DISPLAY "EG"
           INVOKE OEG "M" USING EL
           INVOKE OEG "M" USING GR
           INVOKE OEG "M" USING BY CONTENT EL
           INVOKE OEG "M" USING BY CONTENT GR
           INVOKE OEG "M" USING BY CONTENT EJ
           INVOKE OEG "M" USING BY CONTENT "ABCD"
           DISPLAY "GE"
           INVOKE OGE "M" USING EL
           INVOKE OGE "M" USING GR
           INVOKE OGE "M" USING BY CONTENT EL
           INVOKE OGE "M" USING BY CONTENT GR
           INVOKE OGE "M" USING BY CONTENT EJ
           INVOKE OGE "M" USING BY CONTENT "ABCD"
           DISPLAY "UNIVERSAL"
           SET U TO OEG
           INVOKE U "M" USING EL
           INVOKE U "M" USING GR
           SET U TO OGE
           INVOKE U "M" USING EL
           INVOKE U "M" USING GR
           SET U TO OD
           INVOKE U "M" USING EL
           INVOKE U "M" USING GR
           DISPLAY "D"
           INVOKE OD "M" USING EL
           INVOKE OD "M" USING GR
           INVOKE OD "M" USING BY CONTENT EL
           INVOKE OD "M" USING BY CONTENT GR
           INVOKE OD "M" USING BY CONTENT EJ
           DISPLAY "D AS G"
           SET OG TO OD
           INVOKE OG "M" USING GR
           INVOKE OG "M" USING BY CONTENT EL
           INVOKE OG "M" USING BY CONTENT GR
           DISPLAY "DD AS G"
           INVOKE Q1DD "NEW" RETURNING OG
           INVOKE OG "M" USING GR
           INVOKE OG "M" USING BY CONTENT EL
           INVOKE OG "M" USING BY CONTENT GR
           DISPLAY "GE AS G, E"
           SET OG TO OGE
           SET OE TO OGE
           INVOKE OG "M" USING BY CONTENT EL
           INVOKE OG "M" USING BY CONTENT GR
           INVOKE OE "M" USING BY CONTENT EL
           INVOKE OE "M" USING BY CONTENT GR
           INVOKE OE "M" USING BY CONTENT EJ
           DISPLAY "SELF"
           INVOKE OG "VIAG" USING EL GR
           INVOKE OEG "VIAG" USING EL GR
           INVOKE OD "VIAG" USING EL GR
           DISPLAY "SUPER"
           INVOKE OD "VIAS"

           STOP RUN.
       END PROGRAM PBQ1.
