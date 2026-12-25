      *>--- conformance-case
      *> id: s14-only-argument
      *> rules: [2002-SR-14.7.1.2.2-2, 2014-SR-14.8.1.2.2-2,
      *>    GR-14.8.2.3.3-2]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the declared types and the INVOKE show it"}
      *> control: s14-only-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.3 (ACTIVE-CLASS formal, condition 2): on the
      *> marked line SET of X, described without ONLY, into an ONLY
      *> reference of the class is not valid. Condition 1 fails too:
      *> neither SELF nor SUPER invokes.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14OAC INHERITS FROM BASE.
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
       END OBJECT.
       END CLASS S14OAC.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14OAS INHERITS FROM S14OAC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14OAC.
       END CLASS S14OAS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14OAC
           CLASS S14OAS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE S14OAC ONLY.
       01 X USAGE OBJECT REFERENCE S14OAC.
       01 AO USAGE OBJECT REFERENCE S14OAC ONLY.
       01 AS1 USAGE OBJECT REFERENCE S14OAS ONLY.
       01 AFO USAGE OBJECT REFERENCE FACTORY OF S14OAC ONLY.
       PROCEDURE DIVISION.
       P1.
           INVOKE S14OAC "NEW" RETURNING R
           SET X TO R
           SET AO TO R
           SET AS1 TO NULL
           SET AFO TO NULL
<<         INVOKE R "M" USING BY CONTENT X
           STOP RUN.
       END PROGRAM S14OAM.
