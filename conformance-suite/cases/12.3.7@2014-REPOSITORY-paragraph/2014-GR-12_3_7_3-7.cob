      *>--- conformance-case
      *> id: 2014-GR-12_3_7_3-7
      *> rules: [2014-GR-12.3.7.3-7, GR-12.3.8.4-7]
      *> flag: {kind: syntax, at: {from: 2014}, why: "the general rule says
      *>    where the name may be specified; a program that names it
      *>    elsewhere is refused"}
      *> control: 2014-GR-12_3_7_3-7-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2014:12.3.7.3 GR7, §2023:12.3.8.4 GR7: "If interface-name-1 is
      *> an interface described with the USING phrase, interface-name-1
      *> may be specified only in the REPOSITORY paragraph." S021PIF has
      *> the USING phrase, and the USAGE clause names it. The REPOSITORY
      *> paragraph names it twice, which the rule allows.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021C INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS S021C.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S021PIF USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END INTERFACE S021PIF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021G7.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S021C
           INTERFACE S021PIF
           INTERFACE S021EXP EXPANDS S021PIF USING S021C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 R USAGE OBJECT REFERENCE S021PIF.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
