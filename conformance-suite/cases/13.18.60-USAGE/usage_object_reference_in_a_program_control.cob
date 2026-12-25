      *>--- conformance-case
      *> id: usage_object_reference_in_a_program_control
      *> rules: [SR-13.18.60.3-16, 2014-SR-13.18.60.2-16,
      *>    2002-SR-13.16.58.2-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR16. The control of
      *> usage-active-class-local-storage-of-a-program and
      *> usage-active-class-linkage-of-a-program: the object references
      *> of the program ACTCLSP have no ACTIVE-CLASS phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACTCLSM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NO ACTIVE-CLASS".
           STOP RUN.
       END PROGRAM ACTCLSM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACTCLSP.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  A USAGE OBJECT REFERENCE.
       LINKAGE SECTION.
       01  B USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING B.
       SUB-P.
           GOBACK.
       END PROGRAM ACTCLSP.
