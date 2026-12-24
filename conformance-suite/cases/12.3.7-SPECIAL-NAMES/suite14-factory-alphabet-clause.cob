      *>--- conformance-case
      *> id: suite14-factory-alphabet-clause
      *> rules: [SR-12.3.7.3-2, 2014-SR-12.3.6.2-2, 2002-SR-12.2.6.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_special_names_empty_in_object
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR2: "In a factory definition or instance
      *> definition, the only clauses that may be specified are the
      *> CURSOR and CRT STATUS clauses."
      *> The SPECIAL-NAMES paragraph of a factory definition has the
      *> clause ALPHABET AL.
       IDENTIFICATION DIVISION.
       CLASS-ID. W2QPEBPK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET AL IS "B" "A".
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
       END CLASS W2QPEBPK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W2QPEBP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W2QPEBPK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W2QPEBPK.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W2QPEBPK "NEW" RETURNING O
           INVOKE O "SHOW-IT"
           STOP RUN.
       END PROGRAM W2QPEBP.
