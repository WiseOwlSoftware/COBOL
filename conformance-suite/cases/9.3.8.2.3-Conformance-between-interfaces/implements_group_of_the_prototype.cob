      *>--- conformance-case
      *> id: implements_group_of_the_prototype
      *> rules: [GR-9.3.8.2.3-p3, 2014-GR-9.3.8.1.2-p2,
      *>    2002-GR-9.3.7.1.2-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:9.3.8.2.3 (§2014:9.3.8.1.2, §2002:9.3.7.1.2): "An
      *> alphanumeric group item that is not strongly typed is, for the
      *> purpose of conformance checking, considered to be equivalent
      *> to an elementary alphanumeric data item of the same length."
      *> The parameter of the prototype is the group, of 2 and 4
      *> character positions, and that of the class is PIC X(6). The
      *> argument is elementary, as the parameter of the class is.
      *> Fails if the equivalence is applied to a group of the class
      *> alone and the class is refused.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. GRPROI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P.
          05 P1 PIC X(2).
          05 P2 PIC X(4).
       PROCEDURE DIVISION USING BY REFERENCE P.
       END METHOD M.
       END INTERFACE GRPROI.
       IDENTIFICATION DIVISION.
       CLASS-ID. GRPROC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE GRPROI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS GRPROI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(6).
       PROCEDURE DIVISION USING BY REFERENCE P.
           DISPLAY "GIVEN " P
           MOVE "XYZ123" TO P.
       END METHOD M.
       END OBJECT.
       END CLASS GRPROC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPROM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GRPROC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE GRPROC.
       01 W PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE GRPROC "NEW" RETURNING O
           INVOKE O "M" USING BY REFERENCE W
           DISPLAY "CONFORMS " W
           STOP RUN.
       END PROGRAM GRPROM.
