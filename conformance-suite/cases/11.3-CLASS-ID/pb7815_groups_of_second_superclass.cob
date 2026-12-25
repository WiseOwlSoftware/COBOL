      *>--- conformance-case
      *> id: pb7815_groups_of_second_superclass
      *> rules: [2002-GR-9.3.9-p2, 2014-GR-9.3.9-p2, GR-11.3.4-2,
      *>    GR-9.3.9-p2]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB7815 - a class that inherits from two has the
      *> methods and the data of both. Q7G has a group in its
      *> object data and a method with a group, holding a table, in
      *> its LOCAL-STORAGE SECTION. Q7EG inherits Q7E Q7G and Q7GE
      *> the reverse, and one program uses both, so the groups are
      *> declared for each class. VIAG displays its group, whose
      *> VALUEs are set at each activation; COUNTUP adds to the
      *> object's own copy of the data.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7E INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. N.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "E-N".
       END METHOD N.
       END OBJECT.
       END CLASS Q7E.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7G INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OG.
           05  OT PIC X(2) VALUE "O=".
           05  ON-1 PIC 99 VALUE 10.
       PROCEDURE DIVISION.
       METHOD-ID. VIAG.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  GR.
           05  GR1 PIC X(4) VALUE "GRUP".
           05  GRT OCCURS 2.
               10  GRN PIC 9 VALUE 7.
       PROCEDURE DIVISION.
           MOVE 3 TO GRN (2).
           DISPLAY GR.
       END METHOD VIAG.
       METHOD-ID. COUNTUP.
       PROCEDURE DIVISION.
           ADD 1 TO ON-1.
           DISPLAY OG.
       END METHOD COUNTUP.
       END OBJECT.
       END CLASS Q7G.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7EG INHERITS Q7E Q7G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7E
           CLASS Q7G.
       END CLASS Q7EG.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7GE INHERITS Q7G Q7E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7G
           CLASS Q7E.
       END CLASS Q7GE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBQ7.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7EG
           CLASS Q7GE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O1 USAGE OBJECT REFERENCE Q7EG.
       01  O2 USAGE OBJECT REFERENCE Q7GE.
       PROCEDURE DIVISION.
           INVOKE Q7EG "NEW" RETURNING O1
           INVOKE Q7GE "NEW" RETURNING O2
           INVOKE O1 "VIAG"
           INVOKE O2 "VIAG"
           INVOKE O1 "COUNTUP"
           INVOKE O1 "COUNTUP"
           INVOKE O2 "COUNTUP"
           STOP RUN.
       END PROGRAM PBQ7.
