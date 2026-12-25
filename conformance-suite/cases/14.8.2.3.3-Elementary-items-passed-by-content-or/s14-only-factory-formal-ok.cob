      *>--- conformance-case
      *> id: s14-only-factory-formal-ok
      *> rules: [2002-SR-14.7.1.2.2-2, 2014-SR-14.8.1.2.2-2,
      *>    GR-14.8.2.3.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-only-factory-formal.
      *> §2014:14.8.1.2.2 SR2 (§2002:14.7.1.2.2 SR2; §2023:14.8.2.3.3):
      *> an ACTIVE-CLASS formal parameter needs "an object reference
      *> described with that class-name and the ONLY phrase, where the
      *> presence or absence of the FACTORY phrase is the same as in the
      *> formal parameter". The formal parameter is described with
      *> FACTORY OF ACTIVE-CLASS, the argument AFO with FACTORY OF the
      *> class ONLY.
      *> Fails if an argument with the FACTORY phrase is always refused.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14OGC-C INHERITS FROM BASE.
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
       END CLASS S14OGC-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14OGS-C INHERITS FROM S14OGC-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14OGC-C.
       END CLASS S14OGS-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OGM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14OGC-C
           CLASS S14OGS-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE S14OGC-C ONLY.
       01 X USAGE OBJECT REFERENCE S14OGC-C.
       01 AO USAGE OBJECT REFERENCE S14OGC-C ONLY.
       01 AS1 USAGE OBJECT REFERENCE S14OGS-C ONLY.
       01 AFO USAGE OBJECT REFERENCE FACTORY OF S14OGC-C ONLY.
       PROCEDURE DIVISION.
       P1.
           INVOKE S14OGC-C "NEW" RETURNING R
           SET X TO R
           SET AO TO R
           SET AS1 TO NULL
           SET AFO TO NULL
           INVOKE R "M" USING BY CONTENT AFO
           STOP RUN.
       END PROGRAM S14OGM-C.
