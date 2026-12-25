      *>--- conformance-case
      *> id: s14-active-class-ok
      *> rules: [2002-SR-14.7.1.2.2-1, 2014-SR-14.8.1.2.2-1,
      *>    GR-14.8.2.3.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of the s14-active-class tests: the same program
      *> with the marked statement made legal. MF has a formal parameter
      *> that is a FACTORY OF ACTIVE-CLASS reference, and its argument is
      *> one too (§2023:14.8.2.3.3 condition 1).
       IDENTIFICATION DIVISION.
       CLASS-ID. S14AIC-C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           DISPLAY "M".
           GOBACK.
       END METHOD M.
       IDENTIFICATION DIVISION.
       METHOD-ID. MF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           DISPLAY "FACTORY FORMAL"
           GOBACK.
       END METHOD MF.
       IDENTIFICATION DIVISION.
       METHOD-ID. N.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 AF USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       01 Q USAGE OBJECT REFERENCE S14AIC-C.
       PROCEDURE DIVISION.
           SET A TO SELF
           SET Q TO SELF
           SET AF TO NULL
           INVOKE SELF "M" USING BY CONTENT A
           INVOKE SELF "MF" USING BY CONTENT AF
           GOBACK.
       END METHOD N.
       END OBJECT.
       END CLASS S14AIC-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14AIS-C INHERITS FROM S14AIC-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14AIC-C.
       END CLASS S14AIS-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14AIM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14AIC-C
           CLASS S14AIS-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE S14AIC-C ONLY.
       PROCEDURE DIVISION.
       P1.
           INVOKE S14AIC-C "NEW" RETURNING R
           INVOKE R "N"
           STOP RUN.
       END PROGRAM S14AIM-C.
