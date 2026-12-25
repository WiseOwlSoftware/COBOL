      *>--- conformance-case
      *> id: locale_clause_of_an_interface_2002
      *> rules: [2002-SR-12.2.6.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR3: "In an interface definition, the
      *> ALPHABET clause, the CURRENCY clause, the DECIMAL-POINT
      *> clause, and the LOCALE clause are the only permitted
      *> clauses."
      *> The interface has all four, in the order of the general
      *> format of 2002, where LOCALE stands before CURRENCY; the
      *> later editions have another order.
      *> Fails if a compiler refuses the LOCALE clause there.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. M108NI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET VOW IS "A" "E"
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
       END INTERFACE M108NI.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108NM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE M108NI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE M108NI.
       PROCEDURE DIVISION.
       MAIN-P.
           SET R TO NULL
           DISPLAY "RUN"
           STOP RUN.
       END PROGRAM M108NM.
