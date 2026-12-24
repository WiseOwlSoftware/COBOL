      *>--- conformance-case
      *> id: suite14-object-dynamic-structure-clause
      *> rules: [SR-12.3.7.3-2, 2014-SR-12.3.6.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_special_names_empty_in_object
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR2: "In a factory definition or instance
      *> definition, the only clauses that may be specified are the
      *> CURSOR and CRT STATUS clauses."
      *> The SPECIAL-NAMES paragraph of an instance definition has the
      *> clause DYNAMIC LENGTH STRUCTURE DS.
       IDENTIFICATION DIVISION.
       CLASS-ID. WYEFYZZK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         DYNAMIC LENGTH STRUCTURE DS IS PREFIXED.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-IT.
       PROCEDURE DIVISION.
           DISPLAY "SHOWN".
       END METHOD SHOW-IT.
       END OBJECT.
       END CLASS WYEFYZZK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WYEFYZZ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WYEFYZZK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WYEFYZZK.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE WYEFYZZK "NEW" RETURNING O
           INVOKE O "SHOW-IT"
           STOP RUN.
       END PROGRAM WYEFYZZ.
