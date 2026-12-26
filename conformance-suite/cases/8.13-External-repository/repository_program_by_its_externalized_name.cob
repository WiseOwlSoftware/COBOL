      *>--- conformance-case
      *> id: repository_program_by_its_externalized_name
      *> rules: [GR-8.13-p1, 2014-GR-8.13-p1, 2002-GR-8.13-p1,
      *>    2002-GR-12.2.7.3-10, 2014-GR-12.3.7.3-10, GR-12.3.8.4-10]
      *> accept: {from: 2002}
      *> files: [C8BRAI.cbl]
      *> compilations: ["C8BRAI.cbl update", "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:8.13 p1: the external repository has "the externalized
      *> name of the source unit". C8BRAI, compiled first with the
      *> update asked for, has the program-name C8BRAI and the
      *> externalized name C8BRAX. The program-specifier here has the
      *> phrase AS "C8BRAX", so "the details are taken from the external
      *> repository for the program with the same name as the
      *> externalized name of the program prototype. That program is the
      *> one that will be called" (§2023:12.3.8.4 GR10 c).
      *> Fails if the repository holds the program-name in place of the
      *> externalized name: nothing is known of C8BRAX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PP AS "C8BRAX".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL PP USING A
           STOP RUN.
       END PROGRAM C8BRAM.
