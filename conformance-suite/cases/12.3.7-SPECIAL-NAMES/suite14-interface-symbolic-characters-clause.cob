      *>--- conformance-case
      *> id: suite14-interface-symbolic-characters-clause
      *> rules: [SR-12.3.7.3-3, 2014-SR-12.3.6.2-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_special_names_of_an_interface
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR3: "In an interface definition, the ALPHABET
      *> clause, the CURRENCY clause, the DECIMAL-POINT clause, and the
      *> LOCALE clause are the only permitted clauses."
      *> The SPECIAL-NAMES paragraph of an interface has the clause
      *> SYMBOLIC CHARACTERS SY.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W5M7KS9I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA
<<         SYMBOLIC CHARACTERS SY IS 1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC U9,9.
       PROCEDURE DIVISION USING V.
       END METHOD SHOW-IT.
       END INTERFACE W5M7KS9I.
       IDENTIFICATION DIVISION.
       CLASS-ID. W5M7KS9K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS BASE
           INTERFACE W5M7KS9I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W5M7KS9I.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC U9,9.
       PROCEDURE DIVISION USING V.
           DISPLAY V.
       END METHOD SHOW-IT.
       END OBJECT.
       END CLASS W5M7KS9K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5M7KS9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS W5M7KS9K
           INTERFACE W5M7KS9I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W5M7KS9K.
       01 R USAGE OBJECT REFERENCE W5M7KS9I.
       01 V PIC U9,9.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W5M7KS9K "NEW" RETURNING O
           SET R TO O
           MOVE 2,5 TO V
           INVOKE R "SHOW-IT" USING V
           STOP RUN.
       END PROGRAM W5M7KS9.
