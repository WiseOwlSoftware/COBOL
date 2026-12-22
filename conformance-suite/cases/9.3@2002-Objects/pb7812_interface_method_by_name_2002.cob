      *>--- conformance-case
      *> id: pb7812_interface_method_by_name_2002
      *> rules: [2002-GR-9.3.5-L2.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7812 - at COBOL-2002 a method is bound by its name:
      *> "if a method with the method-name specified in the invocation
      *> is defined in the class of the object, that method is bound"
      *> (§2002:9.3.5). The prototype of R782I has a PIC X(4) formal
      *> and the M of R782G, which implements it, a group formal of 4
      *> characters, and M runs for an elementary argument by reference
      *> and by content, and for a group: G-M three times. From
      *> COBOL-2014 the first of these matches no method
      *> (pb7812_interface_method_of_other_kind).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R782MN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R782G
           INTERFACE R782I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EL PIC X(4) VALUE "ELEM".
       01  GR.
           05  GR1 PIC X(4) VALUE "GRUP".
       01  I USAGE OBJECT REFERENCE R782I.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE R782G "NEW" RETURNING I.
           INVOKE I "M" USING EL.
           DISPLAY "AFTER-REFERENCE".
           INVOKE I "M" USING BY CONTENT EL.
           DISPLAY "AFTER-CONTENT".
           INVOKE I "M" USING GR.
           STOP RUN.
       END PROGRAM R782MN.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. R782I.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
       END METHOD M.
       END INTERFACE R782I.
       IDENTIFICATION DIVISION.
       CLASS-ID. R782G INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE R782I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS R782I.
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
       END CLASS R782G.
