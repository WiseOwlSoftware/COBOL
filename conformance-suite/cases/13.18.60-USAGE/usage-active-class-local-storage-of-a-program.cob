      *>--- conformance-case
      *> id: usage-active-class-local-storage-of-a-program
      *> rules: [SR-13.18.60.3-16, 2014-SR-13.18.60.2-16,
      *>    2002-SR-13.16.58.2-15]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: usage_object_reference_in_a_program_control
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR16 (§2014:13.18.60.2 SR16, §2002:13.16.58.2
      *> SR15): "The ACTIVE-CLASS phrase may be specified only in a
      *> factory definition, an instance definition, or the linkage or
      *> local-storage section of a method definition." The marked
      *> entry is in the local-storage section of a program. Fails if
      *> the phrase is accepted in that section of any source unit.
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
<<     01  A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       LINKAGE SECTION.
       01  B USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING B.
       SUB-P.
           GOBACK.
       END PROGRAM ACTCLSP.
