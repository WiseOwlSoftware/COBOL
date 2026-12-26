      *>--- conformance-case
      *> id: suite14-set-active-class-to-class
      *> rules: [2002-SR-14.8.35.2-14, 2014-SR-14.9.35.2-14,
      *>    SR-14.9.39.3-14, 2002-GR-13.16.58.3-14,
      *>    2014-GR-13.18.60.3-21, GR-13.18.60.4-22]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the class of
      *>    each reference is in its description"}
      *> control: suite14_set_active_class_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.2 SR14: "If the data item referenced by
      *> identifier-3 is described with an ACTIVE-CLASS phrase, the
      *> data item referenced by identifier-4 shall be one of the
      *> following:" an object reference described with the
      *> ACTIVE-CLASS phrase, SELF, or NULL. C1 is described with the
      *> class-name of the class itself.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W14ACI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. RUNIT.
       PROCEDURE DIVISION.
       END METHOD RUNIT.
       END INTERFACE W14ACI.
       IDENTIFICATION DIVISION.
       CLASS-ID. W14ACC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W14ACI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W14ACI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. RUNIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  R1 USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01  R2 USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01  C1 USAGE OBJECT REFERENCE W14ACC.
       01  U1 USAGE OBJECT REFERENCE.
       01  I1 USAGE OBJECT REFERENCE W14ACI.
       PROCEDURE DIVISION.
       MAIN-P.
           SET C1 U1 I1 TO NULL
           SET R1 TO SELF
           IF R1 = SELF
               DISPLAY "SELF"
           END-IF
<<         SET R2 TO C1
           IF R2 = SELF
               DISPLAY "ACTIVE-CLASS"
           END-IF
           SET R2 TO NULL
           IF R2 = NULL
               DISPLAY "NULL"
           END-IF.
       END METHOD RUNIT.
       END OBJECT.
       END CLASS W14ACC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WADB2EF5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W14ACC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE W14ACC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W14ACC "NEW" RETURNING O
           INVOKE O "RUNIT"
           STOP RUN.
       END PROGRAM WADB2EF5.
