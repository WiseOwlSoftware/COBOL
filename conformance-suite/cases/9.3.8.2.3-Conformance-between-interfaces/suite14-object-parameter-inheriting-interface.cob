      *>--- conformance-case
      *> id: suite14-object-parameter-inheriting-interface
      *> rules: [GR-9.3.8.2.3-2, 2014-GR-9.3.8.1.2-2,
      *>    2002-GR-9.3.7.1.2-2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the implementing interface shall
      *>    satisfy, a requirement on the source text"}
      *> control: suite14_object_parameters_same_description
      *> source-format: fixed
      *>---
      *> §2014:9.3.8.1.2 GR2b: "the corresponding parameter in
      *> interface-1 is described with the same interface- name."
      *> The class names an interface that inherits from the one the
      *> interface names; the rule asks for the same.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W167HZ46A.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE W167HZ46A.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W167HZ46B INHERITS FROM W167HZ46A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE W167HZ46A.
       END INTERFACE W167HZ46B.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W167HZ46I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE W167HZ46A.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE W167HZ46A.
       PROCEDURE DIVISION USING L1.
       END METHOD M1.
       END INTERFACE W167HZ46I.
       IDENTIFICATION DIVISION.
       CLASS-ID. W167HZ46K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W167HZ46I
           INTERFACE W167HZ46B.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W167HZ46I.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE W167HZ46B.
       PROCEDURE DIVISION USING L1.
           DISPLAY "M1".
       END METHOD M1.
       END OBJECT.
       END CLASS W167HZ46K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W167HZ46.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W167HZ46K
           INTERFACE W167HZ46I
           INTERFACE W167HZ46A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W167HZ46K.
       01 R USAGE OBJECT REFERENCE W167HZ46I.
       01 S USAGE OBJECT REFERENCE W167HZ46I.
       01 V1 USAGE OBJECT REFERENCE W167HZ46A.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W167HZ46K "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1" USING V1
           STOP RUN.
       END PROGRAM W167HZ46.
