      *>--- conformance-case
      *> id: suite14-object-decimal-point-clause
      *> rules: [SR-12.3.7.3-2, 2014-SR-12.3.6.2-2, 2002-SR-12.2.6.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_special_names_empty_in_object
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR2: "In a factory definition or instance
      *> definition, the only clauses that may be specified are the
      *> CURSOR and CRT STATUS clauses."
      *> The SPECIAL-NAMES paragraph of an instance definition has the
      *> clause DECIMAL-POINT.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1TRDYDOK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         DECIMAL-POINT IS COMMA.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-IT.
       PROCEDURE DIVISION.
           DISPLAY "SHOWN".
       END METHOD SHOW-IT.
       END OBJECT.
       END CLASS W1TRDYDOK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1TRDYDO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1TRDYDOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1TRDYDOK.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1TRDYDOK "NEW" RETURNING O
           INVOKE O "SHOW-IT"
           STOP RUN.
       END PROGRAM W1TRDYDO.
