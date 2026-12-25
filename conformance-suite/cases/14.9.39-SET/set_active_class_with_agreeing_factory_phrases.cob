      *>--- conformance-case
      *> id: set_active_class_with_agreeing_factory_phrases
      *> rules: [SR-14.9.39.3-14, 2014-SR-14.9.35.2-14,
      *>    2002-SR-14.8.35.2-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The legal program of set-active-class-factory-phrases-differ
      *> and set-active-class-to-self-of-the-factory.
      *> §2023:14.9.39.3 SR14 (§2014:14.9.35.2 SR14, §2002:14.8.35.2
      *> SR14): R1 and R2 are described with ACTIVE-CLASS, both without
      *> FACTORY; and SELF in a method of the factory definition is the
      *> sender for F1, described with FACTORY OF ACTIVE-CLASS.
       IDENTIFICATION DIVISION.
       CLASS-ID. SACFPC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MF.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 F1 USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       01 F3 USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       01 R0 USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
       M-P.
           SET R0 TO NULL
           SET F1 TO SELF
           SET F3 TO F1
           IF R0 = NULL AND F3 = SELF
               DISPLAY "FACTORY METHOD"
           END-IF.
       END METHOD MF.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MO.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R1 USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 R2 USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 F2 USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION.
       M-P.
           SET R2 TO SELF
           SET F2 TO NULL
           SET R1 TO R2
           IF R1 = SELF AND F2 = NULL
               DISPLAY "OBJECT METHOD"
           END-IF.
       END METHOD MO.
       END OBJECT.
       END CLASS SACFPC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SACFPM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SACFPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE SACFPC.
       PROCEDURE DIVISION.
       M-P.
           INVOKE SACFPC "MF"
           INVOKE SACFPC "NEW" RETURNING O
           INVOKE O "MO"
           STOP RUN.
       END PROGRAM SACFPM.
