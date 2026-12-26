      *>--- conformance-case
      *> id: suite14_locale_clause_of_an_interface
      *> rules: [SR-12.3.7.3-3, 2014-SR-12.3.6.2-3,
      *>    2002-SR-12.2.6.2-3]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR3: "In an interface definition, the ALPHABET
      *> clause, the CURRENCY clause, the DECIMAL-POINT clause, and the
      *> LOCALE clause are the only permitted clauses."
      *> §2002:12.2.6.2 SR3 is the same rule.
      *> The interface has a LOCALE clause beside the two that its
      *> parameter needs.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WZ5V766I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA
           LOCALE LX IS SUITE-LOCALE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC U9,9.
       PROCEDURE DIVISION USING V.
       END METHOD SHOW-IT.
       END INTERFACE WZ5V766I.
       IDENTIFICATION DIVISION.
       CLASS-ID. WZ5V766K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS BASE
           INTERFACE WZ5V766I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS WZ5V766I.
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
       END CLASS WZ5V766K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WZ5V766.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS WZ5V766K
           INTERFACE WZ5V766I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WZ5V766K.
       01 R USAGE OBJECT REFERENCE WZ5V766I.
       01 V PIC U9,9.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE WZ5V766K "NEW" RETURNING O
           SET R TO O
           MOVE 2,5 TO V
           INVOKE R "SHOW-IT" USING V
           STOP RUN.
       END PROGRAM WZ5V766.
