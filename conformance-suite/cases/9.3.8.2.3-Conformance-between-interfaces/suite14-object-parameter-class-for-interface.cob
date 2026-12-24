      *>--- conformance-case
      *> id: suite14-object-parameter-class-for-interface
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
      *> The class names a class that implements the interface the
      *> interface names; the rule asks for the same interface-name.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W1JKYXKZA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE W1JKYXKZA.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1JKYXKZX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W1JKYXKZA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W1JKYXKZA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS W1JKYXKZX.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W1JKYXKZI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE W1JKYXKZA.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE W1JKYXKZA.
       PROCEDURE DIVISION USING L1.
       END METHOD M1.
       END INTERFACE W1JKYXKZI.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1JKYXKZK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W1JKYXKZI
           CLASS W1JKYXKZX.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W1JKYXKZI.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE W1JKYXKZX.
       PROCEDURE DIVISION USING L1.
           DISPLAY "M1".
       END METHOD M1.
       END OBJECT.
       END CLASS W1JKYXKZK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1JKYXKZ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1JKYXKZK
           INTERFACE W1JKYXKZI
           INTERFACE W1JKYXKZA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1JKYXKZK.
       01 R USAGE OBJECT REFERENCE W1JKYXKZI.
       01 S USAGE OBJECT REFERENCE W1JKYXKZI.
       01 V1 USAGE OBJECT REFERENCE W1JKYXKZA.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1JKYXKZK "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1" USING V1
           STOP RUN.
       END PROGRAM W1JKYXKZ.
