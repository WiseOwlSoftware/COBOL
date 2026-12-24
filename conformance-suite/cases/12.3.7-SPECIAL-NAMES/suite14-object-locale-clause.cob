      *>--- conformance-case
      *> id: suite14-object-locale-clause
      *> rules: [SR-12.3.7.3-2, 2014-SR-12.3.6.2-2, 2002-SR-12.2.6.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_special_names_empty_in_object
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR2: "In a factory definition or instance
      *> definition, the only clauses that may be specified are the
      *> CURSOR and CRT STATUS clauses."
      *> The SPECIAL-NAMES paragraph of an instance definition has the
      *> clause LOCALE LX.
       IDENTIFICATION DIVISION.
       CLASS-ID. WR4BSJ1K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         LOCALE LX IS SUITE-LOCALE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-IT.
       PROCEDURE DIVISION.
           DISPLAY "SHOWN".
       END METHOD SHOW-IT.
       END OBJECT.
       END CLASS WR4BSJ1K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WR4BSJ1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WR4BSJ1K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WR4BSJ1K.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE WR4BSJ1K "NEW" RETURNING O
           INVOKE O "SHOW-IT"
           STOP RUN.
       END PROGRAM WR4BSJ1.
