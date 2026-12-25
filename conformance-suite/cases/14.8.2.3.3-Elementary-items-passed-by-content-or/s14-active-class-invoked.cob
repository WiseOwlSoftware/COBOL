      *>--- conformance-case
      *> id: s14-active-class-invoked
      *> rules: [2002-SR-14.7.1.2.2-1, 2014-SR-14.8.1.2.2-1,
      *>    GR-14.8.2.3.3-1]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the declared types and the INVOKE show it"}
      *> control: s14-active-class-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.3 (ACTIVE-CLASS formal, condition 1): on the
      *> marked line the method is invoked with Q, not with SELF, SUPER
      *> or an ACTIVE-CLASS reference. Condition 2 fails too: no
      *> class-name or ONLY reference invokes.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14AIC INHERITS FROM BASE.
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
       METHOD-ID. N.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 AF USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       01 Q USAGE OBJECT REFERENCE S14AIC.
       PROCEDURE DIVISION.
           SET A TO SELF
           SET Q TO SELF
           SET AF TO NULL
<<         INVOKE Q "M" USING BY CONTENT A
           GOBACK.
       END METHOD N.
       END OBJECT.
       END CLASS S14AIC.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14AIS INHERITS FROM S14AIC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14AIC.
       END CLASS S14AIS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14AIM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14AIC
           CLASS S14AIS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE S14AIC ONLY.
       PROCEDURE DIVISION.
       P1.
           INVOKE S14AIC "NEW" RETURNING R
           INVOKE R "N"
           STOP RUN.
       END PROGRAM S14AIM.
