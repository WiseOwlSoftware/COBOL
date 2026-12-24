      *>--- conformance-case
      *> id: suite14-interface-order-table-clause
      *> rules: [SR-12.3.7.3-3, 2014-SR-12.3.6.2-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_special_names_of_an_interface
      *> requires: [A.3-25]
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR3: "In an interface definition, the ALPHABET
      *> clause, the CURRENCY clause, the DECIMAL-POINT clause, and the
      *> LOCALE clause are the only permitted clauses."
      *> The SPECIAL-NAMES paragraph of an interface has the clause
      *> ORDER TABLE OT.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WYQ4DLCI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA
<<         ORDER TABLE OT IS "ISO14651_2010_TABLE1".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC U9,9.
       PROCEDURE DIVISION USING V.
       END METHOD SHOW-IT.
       END INTERFACE WYQ4DLCI.
       IDENTIFICATION DIVISION.
       CLASS-ID. WYQ4DLCK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS BASE
           INTERFACE WYQ4DLCI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS WYQ4DLCI.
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
       END CLASS WYQ4DLCK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WYQ4DLC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS WYQ4DLCK
           INTERFACE WYQ4DLCI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WYQ4DLCK.
       01 R USAGE OBJECT REFERENCE WYQ4DLCI.
       01 V PIC U9,9.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE WYQ4DLCK "NEW" RETURNING O
           SET R TO O
           MOVE 2,5 TO V
           INVOKE R "SHOW-IT" USING V
           STOP RUN.
       END PROGRAM WYQ4DLC.
