      *>--- conformance-case
      *> id: pb7011_skeleton_reads_its_definitions_define
      *> rules: [SR-12.3.8.3-6, GR-12.3.8.4-5, SR-13.10.3-8]
      *> accept: [2002, 2014, 2023]
      *> files: [pb7011_define_lib.cbl]
      *> build: ["pb7011_define_lib.cbl > P7011LIB", "{self}"]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7011. 7.3.11.4 general rule 1: in text that follows a
      *> DEFINE directive, the compilation variable may be used in a
      *> constant entry where the FROM phrase is specified. The constant
      *> entry K of the parameterized class P7011-Hold is text of the
      *> library group, whose DEFINE gave XV the value 5; this group
      *> expands that class, and defines XV as 9 itself, which does not
      *> reach the library's text. K is therefore 5: "K 5".
       >>DEFINE XV AS 9
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7011EXP.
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
           INVOKE HOLD-BOX "NEW" RETURNING HB
           INVOKE HB "SHOW-IT"
           STOP RUN.
       END PROGRAM P7011EXP.
