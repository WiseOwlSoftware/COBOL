      *>--- conformance-case
      *> id: suite14-interface-dynamic-structure-clause
      *> rules: [SR-12.3.7.3-3, 2014-SR-12.3.6.2-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_special_names_of_an_interface
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR3: "In an interface definition, the ALPHABET
      *> clause, the CURRENCY clause, the DECIMAL-POINT clause, and the
      *> LOCALE clause are the only permitted clauses."
      *> The SPECIAL-NAMES paragraph of an interface has the clause
      *> DYNAMIC LENGTH STRUCTURE DS.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W17RANOPI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA
<<         DYNAMIC LENGTH STRUCTURE DS IS PREFIXED.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC U9,9.
       PROCEDURE DIVISION USING V.
       END METHOD SHOW-IT.
       END INTERFACE W17RANOPI.
       IDENTIFICATION DIVISION.
       CLASS-ID. W17RANOPK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS BASE
           INTERFACE W17RANOPI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W17RANOPI.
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
       END CLASS W17RANOPK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W17RANOP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS W17RANOPK
           INTERFACE W17RANOPI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W17RANOPK.
       01 R USAGE OBJECT REFERENCE W17RANOPI.
       01 V PIC U9,9.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W17RANOPK "NEW" RETURNING O
           SET R TO O
           MOVE 2,5 TO V
           INVOKE R "SHOW-IT" USING V
           STOP RUN.
       END PROGRAM W17RANOP.
