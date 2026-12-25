      *>--- conformance-case
      *> id: pb7810_search_object_argument
      *> rules: [2014-GR-9.3.6-L2.2, GR-9.3.6-L2.2,
      *>    2014-GR-9.3.6-L2.4, GR-9.3.6-L2.4, 2014-GR-9.3.6-L4.2,
      *>    GR-9.3.6-L4.2, 2014-GR-9.3.6-p9, GR-9.3.6-p9]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB7810 - an object reference argument in the
      *> search of §2023:9.3.6 and §2014:9.3.6. Q5E's M has a PIC
      *> X(4) and a Q5X reference (E-M), Q5G's M a group and a Q5X
      *> reference (G-M); Q5EG inherits Q5E Q5G, Q5GE the reverse.
      *> An argument passed by content is an exact match of an
      *> object reference formal only when it is described with the
      *> same object-class-name: OX (a Q5X reference) is one, OZ (a
      *> Q5Z reference, a subclass's) matches and is not one. "A
      *> method invocation is considered to match exactly if all
      *> parameters match exactly", so with OX the first argument
      *> decides (EL: E-M, GR: G-M), and with OZ no method is an
      *> exact match and the first class in the INHERITS order is
      *> bound, whatever the first argument is: E-M twice for Q5EG,
      *> G-M twice for Q5GE.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q5X INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS Q5X.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q5Z INHERITS Q5X.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q5X.
       END CLASS Q5Z.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q5E INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS Q5X.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       01  O USAGE OBJECT REFERENCE Q5X.
       PROCEDURE DIVISION USING P O.
           DISPLAY "E-M".
       END METHOD M.
       END OBJECT.
       END CLASS Q5E.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q5G INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS Q5X.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P.
           05  P1 PIC X(4).
       01  O USAGE OBJECT REFERENCE Q5X.
       PROCEDURE DIVISION USING P O.
           DISPLAY "G-M".
       END METHOD M.
       END OBJECT.
       END CLASS Q5G.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q5EG INHERITS Q5E Q5G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q5E
           CLASS Q5G.
       END CLASS Q5EG.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q5GE INHERITS Q5G Q5E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q5G
           CLASS Q5E.
       END CLASS Q5GE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBQ5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q5X
           CLASS Q5Z
           CLASS Q5EG
           CLASS Q5GE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EL PIC X(4) VALUE "ELEM".
       01  GR.
           05  GR1 PIC X(4) VALUE "GRUP".
       01  OX USAGE OBJECT REFERENCE Q5X.
       01  OZ USAGE OBJECT REFERENCE Q5Z.
       01  OEG USAGE OBJECT REFERENCE Q5EG.
       01  OGE USAGE OBJECT REFERENCE Q5GE.
       PROCEDURE DIVISION.
           INVOKE Q5X "NEW" RETURNING OX
           INVOKE Q5Z "NEW" RETURNING OZ
           INVOKE Q5EG "NEW" RETURNING OEG
           INVOKE Q5GE "NEW" RETURNING OGE
           INVOKE OEG "M" USING BY CONTENT EL
               BY CONTENT OX
           INVOKE OEG "M" USING BY CONTENT GR
               BY CONTENT OX
           INVOKE OEG "M" USING BY CONTENT EL
               BY CONTENT OZ
           INVOKE OEG "M" USING BY CONTENT GR
               BY CONTENT OZ
           INVOKE OGE "M" USING BY CONTENT EL
               BY CONTENT OX
           INVOKE OGE "M" USING BY CONTENT GR
               BY CONTENT OX
           INVOKE OGE "M" USING BY CONTENT EL
               BY CONTENT OZ
           INVOKE OGE "M" USING BY CONTENT GR
               BY CONTENT OZ
           STOP RUN.
       END PROGRAM PBQ5.
