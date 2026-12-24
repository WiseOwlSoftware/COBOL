      *>--- conformance-case
      *> id: suite14_special_names_of_an_interface
      *> rules: [SR-12.3.7.3-3, 2014-SR-12.3.6.2-3, 2002-SR-12.2.6.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR3: "In an interface definition, the ALPHABET
      *> clause, the CURRENCY clause, the DECIMAL-POINT clause, and the
      *> LOCALE clause are the only permitted clauses."
      *> The interface has an ALPHABET, a CURRENCY and a DECIMAL-POINT
      *> clause, and the parameter of its method is edited with the
      *> currency symbol and the decimal comma; the class that
      *> implements it writes the same two clauses. The control of the
      *> cases with a clause an interface does not permit.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W1WNV37WI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "B" "A"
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
       END INTERFACE W1WNV37WI.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1WNV37WK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS BASE
           INTERFACE W1WNV37WI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W1WNV37WI.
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
       END CLASS W1WNV37WK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1WNV37W.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS W1WNV37WK
           INTERFACE W1WNV37WI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1WNV37WK.
       01 R USAGE OBJECT REFERENCE W1WNV37WI.
       01 V PIC U9,9.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1WNV37WK "NEW" RETURNING O
           SET R TO O
           MOVE 2,5 TO V
           INVOKE R "SHOW-IT" USING V
           STOP RUN.
       END PROGRAM W1WNV37W.
