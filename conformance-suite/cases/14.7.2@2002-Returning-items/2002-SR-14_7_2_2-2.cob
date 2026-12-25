      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-2
      *> rules: [2002-SR-14.7.2.2-2, 2014-SR-14.8.2.2-2,
      *>    2014-GR-9.3.6-L3.6, GR-14.8.3.3-2, 2002-SR-14.8.22.2-5]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the 2023 text states the rule among its general
      *>    rules of conformance"}
      *> control: 2002-SR-14_7_2_2-2-ok
      *> source-format: fixed
      *>---
      *> §2002:14.7.2.2 rule 2 (§2014:14.8.2.2, §2023:14.8.3.3): a method
      *> with an ACTIVE-CLASS returning item, "invoked with a class-name",
      *> has a sending operand described with that class-name and ONLY, and
      *> with the FACTORY phrase only if the returning item has it. MAKE
      *> returns an object, and R-F is described with FACTORY. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       CLASS-ID. A26CNC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING LS-R.
           INVOKE SELF "NEW" RETURNING LS-R.
       END METHOD MAKE.
       END FACTORY.
       END CLASS A26CNC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26CNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS A26CNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R-F USAGE OBJECT REFERENCE FACTORY OF A26CNC.
       01 R-O USAGE OBJECT REFERENCE A26CNC.
       PROCEDURE DIVISION.
<<         INVOKE A26CNC "MAKE" RETURNING R-F.
           GOBACK.
       END PROGRAM A26CNM.
