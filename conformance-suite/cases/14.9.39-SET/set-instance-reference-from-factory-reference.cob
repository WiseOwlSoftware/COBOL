      *>--- conformance-case
      *> id: set-instance-reference-from-factory-reference
      *> rules: [SR-14.9.39.3-12, 2014-SR-14.9.35.2-12,
      *>    2002-SR-14.8.35.2-12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb389-factory-presence-mismatch-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR12 a) 3 (§2014:14.9.35.2 SR12, §2002:14.8.35.2
      *> SR12): "the presence or absence of the FACTORY phrase shall be
      *> the same as in the description of the data item referenced by
      *> identifier-3". The sender F is described with FACTORY and the
      *> receiver I is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETFSRC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SETFSRCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE FACTORY OF SETFSRCC.
       01 I USAGE OBJECT REFERENCE SETFSRCC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE SETFSRCC "NEW" RETURNING I.
<<         SET I TO F.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM SETFSRC.

       IDENTIFICATION DIVISION.
       CLASS-ID. SETFSRCC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS SETFSRCC.
