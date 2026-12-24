      *>--- conformance-case
      *> id: suite14-object-switch-clause
      *> rules: [SR-12.3.7.3-2, 2014-SR-12.3.6.2-2, 2002-SR-12.2.6.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_special_names_empty_in_object
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR2: "In a factory definition or instance
      *> definition, the only clauses that may be specified are the
      *> CURSOR and CRT STATUS clauses."
      *> The SPECIAL-NAMES paragraph of an instance definition names an
      *> external switch.
       IDENTIFICATION DIVISION.
       CLASS-ID. W18723MWK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SUITE-SWITCH IS SW ON STATUS IS SW-ON.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-IT.
       PROCEDURE DIVISION.
           DISPLAY "SHOWN".
       END METHOD SHOW-IT.
       END OBJECT.
       END CLASS W18723MWK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W18723MW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W18723MWK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W18723MWK.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W18723MWK "NEW" RETURNING O
           INVOKE O "SHOW-IT"
           STOP RUN.
       END PROGRAM W18723MW.
