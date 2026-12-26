      *>--- conformance-case
      *> id: interface-locale-clause-2002
      *> rules: [2002-SR-12.2.6.2-3]
      *> accept: [2002]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR3: "In an interface definition, the ALPHABET
      *> clause, the CURRENCY clause, the DECIMAL-POINT clause, and the
      *> LOCALE clause are the only permitted clauses."
      *> The interface has a LOCALE clause beside the two that its
      *> parameter needs, in the sequence of the format of 2002, which
      *> prints LOCALE first (§2002:12.2.6.1). The later formats print
      *> it last: suite14_locale_clause_of_an_interface.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WZ2V766I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LX IS SUITE-LOCALE
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC U9,9.
       PROCEDURE DIVISION USING V.
       END METHOD SHOW-IT.
       END INTERFACE WZ2V766I.
       IDENTIFICATION DIVISION.
       CLASS-ID. WZ2V766K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS BASE
           INTERFACE WZ2V766I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS WZ2V766I.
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
       END CLASS WZ2V766K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WZ2V766.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS WZ2V766K
           INTERFACE WZ2V766I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WZ2V766K.
       01 R USAGE OBJECT REFERENCE WZ2V766I.
       01 V PIC U9,9.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE WZ2V766K "NEW" RETURNING O
           SET R TO O
           MOVE 2,5 TO V
           INVOKE R "SHOW-IT" USING V
           STOP RUN.
       END PROGRAM WZ2V766.
