      *>--- conformance-case
      *> id: suite14_argument_currency_strings_equal
      *> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2,
      *>    2002-SR-14.7.1.2.1-L2.2, 2002-GR-12.2.6.3-1,
      *>    2014-GR-12.3.6.3-1, GR-12.3.7.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.2.1 SRL2.2a: "Currency symbols match if and only
      *> if the corresponding currency strings are the same."
      *> The two PICTURE clauses use different currency symbols for the
      *> same currency string, so they match.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WBXPP32.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       REPOSITORY.
           CLASS WBXPP32C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WBXPP32C.
       01 R PIC U99.99.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE WBXPP32C "NEW" RETURNING O
           MOVE 12 TO R
           INVOKE O "GIVE" USING R
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM WBXPP32.
       IDENTIFICATION DIVISION.
       CLASS-ID. WBXPP32C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "$".
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC $99.99.
       PROCEDURE DIVISION USING L.
       M-P.
           DISPLAY L.
       END METHOD GIVE.
       END OBJECT.
       END CLASS WBXPP32C.
