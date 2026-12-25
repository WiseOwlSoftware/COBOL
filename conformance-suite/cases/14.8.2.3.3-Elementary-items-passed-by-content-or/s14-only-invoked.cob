      *>--- conformance-case
      *> id: s14-only-invoked
      *> rules: [2002-SR-14.7.1.2.2-2, 2014-SR-14.8.1.2.2-2,
      *>    GR-14.8.2.3.3-2]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the declared types and the INVOKE show it"}
      *> control: s14-only-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.3 (ACTIVE-CLASS formal, condition 2): on the
      *> marked line the method is invoked with X, which is described
      *> without ONLY. Condition 1 fails too: neither SELF nor SUPER
      *> invokes.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14OIC INHERITS FROM BASE.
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
       END CLASS S14OIC.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14OIS INHERITS FROM S14OIC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14OIC.
       END CLASS S14OIS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OIM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14OIC
           CLASS S14OIS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE S14OIC ONLY.
       01 X USAGE OBJECT REFERENCE S14OIC.
       01 AO USAGE OBJECT REFERENCE S14OIC ONLY.
       01 AS1 USAGE OBJECT REFERENCE S14OIS ONLY.
       01 AFO USAGE OBJECT REFERENCE FACTORY OF S14OIC ONLY.
       PROCEDURE DIVISION.
       P1.
           INVOKE S14OIC "NEW" RETURNING R
           SET X TO R
           SET AO TO R
           SET AS1 TO NULL
           SET AFO TO NULL
<<         INVOKE X "M" USING BY CONTENT AO
           STOP RUN.
       END PROGRAM S14OIM.
