      *>--- conformance-case
      *> id: pb7011_skeleton_define_refused_at_85
      *> rules: [SR-12.3.8.3-6, GR-12.3.8.4-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7011. The compiler directive DEFINE, the constant
      *> entry and the class-specifier with its EXPANDS phrase are
      *> COBOL-2002 introductions, so the program of
      *> pb7011_skeleton_reads_its_definitions_define is refused below
      *> that edition: wiseowl/diagnostics/
      *> pb7011_skeleton_define_refused_at_85.json.
       >>DEFINE XV AS 9
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7011E85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BOX AS "P7011-Box"
           CLASS HOLD AS "P7011-Hold"
           CLASS HOLD-BOX EXPANDS HOLD USING BOX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 HB USAGE OBJECT REFERENCE HOLD-BOX.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM P7011E85.
