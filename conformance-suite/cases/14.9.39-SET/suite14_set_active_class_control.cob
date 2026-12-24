      *>--- conformance-case
      *> id: suite14_set_active_class_control
      *> rules: [2002-SR-14.8.35.2-14, 2014-SR-14.9.35.2-14,
      *>    SR-14.9.39.3-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of the suite14-set-active-class tests. §2014:14.9.35.2
      *> SR14 (§2002:14.8.35.2 SR14, §2023:14.9.39.3 SR14) allows as
      *> the sender for a receiver described with ACTIVE-CLASS: another
      *> such reference with the same FACTORY phrase, SELF, and NULL.
      *> R1 takes SELF, R2 takes R1, and R2 then takes NULL.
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
           SET R2 TO R1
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
       PROGRAM-ID. W2BCBC53.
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
       END PROGRAM W2BCBC53.
