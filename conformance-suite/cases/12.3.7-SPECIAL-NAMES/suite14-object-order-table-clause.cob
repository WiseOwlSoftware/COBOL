      *>--- conformance-case
      *> id: suite14-object-order-table-clause
      *> rules: [SR-12.3.7.3-2, 2014-SR-12.3.6.2-2, 2002-SR-12.2.6.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_special_names_empty_in_object
      *> requires: [A.3-25]
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR2: "In a factory definition or instance
      *> definition, the only clauses that may be specified are the
      *> CURSOR and CRT STATUS clauses."
      *> The SPECIAL-NAMES paragraph of an instance definition has the
      *> clause ORDER TABLE OT.
       IDENTIFICATION DIVISION.
       CLASS-ID. W9K4LI9K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ORDER TABLE OT IS SUITE-ORDER-TABLE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-IT.
       PROCEDURE DIVISION.
           DISPLAY "SHOWN".
       END METHOD SHOW-IT.
       END OBJECT.
       END CLASS W9K4LI9K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W9K4LI9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W9K4LI9K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W9K4LI9K.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W9K4LI9K "NEW" RETURNING O
           INVOKE O "SHOW-IT"
           STOP RUN.
       END PROGRAM W9K4LI9.
