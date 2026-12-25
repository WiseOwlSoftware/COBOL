      *>--- conformance-case
      *> id: pb7810_search_through_interface
      *> rules: [2014-GR-9.3.6-L2.2, GR-9.3.6-L2.2,
      *>    2014-GR-9.3.6-L2.4, GR-9.3.6-L2.4, 2014-GR-9.3.6-L4.3,
      *>    GR-9.3.6-L4.3, 2014-GR-9.3.6-p1, GR-9.3.6-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB7810 - a reference typed by an interface: "it is
      *> the class of the actual object referenced at runtime that
      *> is used in resolving a method invocation" (§2023:9.3.6,
      *> §2014:9.3.6). Q4E implements the interface Q4I with a PIC
      *> X(4) formal (E-M), Q4G has M with a group formal (G-M);
      *> Q4EG inherits Q4E Q4G and Q4GE the reverse. Through the
      *> interface each invocation binds what it binds through a
      *> reference of the object's class: the exact match (EL: E-M,
      *> GR: G-M), and for EJ (JUSTIFIED, by content, an exact
      *> match of neither) the first class in the INHERITS order.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. Q4I.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
       END METHOD M.
       END INTERFACE Q4I.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q4E INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE Q4I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS Q4I.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "E-M".
       END METHOD M.
       END OBJECT.
       END CLASS Q4E.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q4G INHERITS BASE.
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
       END OBJECT.
       END CLASS Q4G.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q4EG INHERITS Q4E Q4G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q4E
           CLASS Q4G.
       END CLASS Q4EG.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q4GE INHERITS Q4G Q4E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q4G
           CLASS Q4E.
       END CLASS Q4GE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBQ4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q4E
           CLASS Q4G
           CLASS Q4EG
           CLASS Q4GE
           INTERFACE Q4I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EL PIC X(4) VALUE "ELEM".
       01  EJ PIC X(4) JUSTIFIED VALUE "JUST".
       01  GR.
           05  GR1 PIC X(4) VALUE "GRUP".
       01  U USAGE OBJECT REFERENCE.
       01  I USAGE OBJECT REFERENCE Q4I.
       PROCEDURE DIVISION.
           INVOKE Q4EG "NEW" RETURNING I
           INVOKE I "M" USING EL
           INVOKE I "M" USING GR
           INVOKE I "M" USING BY CONTENT EL
           INVOKE I "M" USING BY CONTENT GR
           INVOKE I "M" USING BY CONTENT EJ
           INVOKE Q4GE "NEW" RETURNING I
           INVOKE I "M" USING EL
           INVOKE I "M" USING GR
           INVOKE I "M" USING BY CONTENT EL
           INVOKE I "M" USING BY CONTENT GR
           INVOKE I "M" USING BY CONTENT EJ
           STOP RUN.
       END PROGRAM PBQ4.
