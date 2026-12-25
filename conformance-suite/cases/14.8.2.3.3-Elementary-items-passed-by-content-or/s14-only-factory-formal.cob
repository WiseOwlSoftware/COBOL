      *>--- conformance-case
      *> id: s14-only-factory-formal
      *> rules: [2002-SR-14.7.1.2.2-2, 2014-SR-14.8.1.2.2-2,
      *>    GR-14.8.2.3.3-2]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the declared types and the INVOKE show it"}
      *> control: s14-only-factory-formal-ok
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.2.2 SR2 (§2002:14.7.1.2.2 SR2; §2023:14.8.2.3.3):
      *> "the presence or absence of the FACTORY phrase is the same as
      *> in the formal parameter". The formal parameter is described
      *> with FACTORY OF ACTIVE-CLASS, and the argument of the marked
      *> line without FACTORY. Neither SELF nor SUPER invokes.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14OHC INHERITS FROM BASE.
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
       01 P USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           DISPLAY "M".
           GOBACK.
       END METHOD M.
       END OBJECT.
       END CLASS S14OHC.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14OHS INHERITS FROM S14OHC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14OHC.
       END CLASS S14OHS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OHM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14OHC
           CLASS S14OHS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE S14OHC ONLY.
       01 X USAGE OBJECT REFERENCE S14OHC.
       01 AO USAGE OBJECT REFERENCE S14OHC ONLY.
       01 AS1 USAGE OBJECT REFERENCE S14OHS ONLY.
       01 AFO USAGE OBJECT REFERENCE FACTORY OF S14OHC ONLY.
       PROCEDURE DIVISION.
       P1.
           INVOKE S14OHC "NEW" RETURNING R
           SET X TO R
           SET AO TO R
           SET AS1 TO NULL
           SET AFO TO NULL
<<         INVOKE R "M" USING BY CONTENT AO
           STOP RUN.
       END PROGRAM S14OHM.
