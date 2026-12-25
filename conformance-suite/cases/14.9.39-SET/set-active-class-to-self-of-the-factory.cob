      *>--- conformance-case
      *> id: set-active-class-to-self-of-the-factory
      *> rules: [SR-14.9.39.3-14, 2014-SR-14.9.35.2-14,
      *>    2002-SR-14.8.35.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set_active_class_with_agreeing_factory_phrases
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR14 b) 1. (§2014:14.9.35.2 SR14 b) 1.,
      *> §2002:14.8.35.2 SR14 b) 1.): with SELF as the sender and a
      *> receiver without the FACTORY phrase "the method containing the
      *> SET statement shall be defined in the instance definition of
      *> its containing class". MF is a method of the factory
      *> definition, and R0 has no FACTORY phrase.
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
       01 R0 USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
       M-P.
           SET R0 TO NULL
<<         SET R0 TO SELF
           IF R0 = NULL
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
       PROGRAM-ID. SACFPS.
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
       END PROGRAM SACFPS.
