      *>--- conformance-case
      *> id: options_paragraph_of_each_element_of_a_class
      *> rules: [2002-FMT-10.5.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:10.5.1: the format of a factory definition, of an instance
      *> definition and of a method definition each has [
      *> options-paragraph ] after its paragraph. Each of the four here
      *> has one with the ARITHMETIC clause.
      *> Fails if one of them is refused, or if a method does not run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPTELM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OPTELC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE OPTELC.
       PROCEDURE DIVISION.
           INVOKE OPTELC "HI"
           INVOKE OPTELC "NEW" RETURNING O
           INVOKE O "HO"
           STOP RUN.
       END PROGRAM OPTELM.
       IDENTIFICATION DIVISION.
       CLASS-ID. OPTELC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HI.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY METHOD".
       END METHOD HI.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HO.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       PROCEDURE DIVISION.
           DISPLAY "OBJECT METHOD".
       END METHOD HO.
       END OBJECT.
       END CLASS OPTELC.
