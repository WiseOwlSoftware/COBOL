      *>--- conformance-case
      *> id: suite14-factory-dynamic-structure-clause
      *> rules: [SR-12.3.7.3-2, 2014-SR-12.3.6.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_special_names_empty_in_object
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR2: "In a factory definition or instance
      *> definition, the only clauses that may be specified are the
      *> CURSOR and CRT STATUS clauses."
      *> The SPECIAL-NAMES paragraph of a factory definition has the
      *> clause DYNAMIC LENGTH STRUCTURE DS.
       IDENTIFICATION DIVISION.
       CLASS-ID. W18SPUB8K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         DYNAMIC LENGTH STRUCTURE DS IS PREFIXED.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-IT.
       PROCEDURE DIVISION.
           DISPLAY "SHOWN".
       END METHOD SHOW-IT.
       END OBJECT.
       END CLASS W18SPUB8K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W18SPUB8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W18SPUB8K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W18SPUB8K.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W18SPUB8K "NEW" RETURNING O
           INVOKE O "SHOW-IT"
           STOP RUN.
       END PROGRAM W18SPUB8.
